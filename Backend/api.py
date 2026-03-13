from flask import Flask, request, jsonify
from flask_cors import CORS
import requests
import pyodbc
import os
import re
import datetime
from dotenv import load_dotenv
from chardet.universaldetector import UniversalDetector
from rag_system import RAGSystem
from agent_system import SQLAgent

# Load environment variables
load_dotenv()

app = Flask(__name__)
CORS(app)  # Enable CORS for React frontend

# Security Configuration
MAX_ROWS = 1000  # Maximum rows returned per query
QUERY_TIMEOUT = 5  # Query timeout in seconds

# Get script directory for schema file
script_dir = os.path.dirname(os.path.abspath(__file__))

# Database Configuration from Environment Variables
server = os.getenv('DB_SERVER')
database = os.getenv('DB_DATABASE')
username = os.getenv('DB_USERNAME')
password = os.getenv('DB_PASSWORD')
driver = os.getenv('DB_DRIVER', '{ODBC Driver 17 for SQL Server}')

# Initialize RAG System
print("[INIT] Initializing RAG system...")
rag_system = RAGSystem(db_path=os.path.join(script_dir, "chroma_db"))

# Initialize SQL Agent
print("[INIT] Initializing SQL Agent...")
sql_agent = SQLAgent(openai_api_key=os.getenv('OPENAI_API_KEY'))

# Read Schema File
schema_filename = os.path.join(script_dir, "company_industry_db.sql")
detector = UniversalDetector()
with open(schema_filename, "rb") as file:
    for line in file:
        detector.feed(line)
        if detector.done:
            break
    detector.close()

file_encoding = detector.result['encoding']

with open(schema_filename, "r", encoding=file_encoding) as file:
    full_schema = file.read()

# Index schema in RAG system for retrieval
print("[INIT] Indexing schema in RAG system...")
rag_system.index_schema(full_schema)

# Database Connection
def connect_to_db():
    try:
        conn = pyodbc.connect(
            f'DRIVER={driver};SERVER={server};DATABASE={database};UID={username};PWD={password}',
            autocommit=True
        )
        return conn
    except Exception as e:
        print(f"Database connection error: {str(e)}")
        return None

# Generate SQL Query Prompt
def generate_sql_query_prompt(user_prompt, error_message=None):
    prompt = f"""
    The database has the following schema:
    {full_schema}

    Example Queries:
    1. "Select all columns from the clientlist table."
    2. "Retrieve the project name and its start date where the project status is 'active'."
    3. "List all project managers for a given project."

    Generate only the SQL query for the following request:
    {user_prompt}
    """
    
    if error_message:
        prompt += f"""

        The last attempted query resulted in the following error:
        {error_message}

        Please correct the query based on this error and provide a new one.
        """

    prompt += """
    Important: 
    - Do not include any explanations, descriptions, or additional text.
    - Return only the SQL query without any comments.
    """
    
    return prompt

# Validate if question is SQL/database related
def is_database_related_question(user_prompt):
    print(f"\n[VALIDATION] Checking if query is database-related: '{user_prompt}'")
    
    # First, check for common greetings and casual phrases
    casual_patterns = [
        'hi', 'hii', 'hello', 'hey', 'helo', 'hola', 'greetings',
        'good morning', 'good afternoon', 'good evening', 'good night',
        'how are you', 'whats up', "what's up", 'sup', 'yo',
        'thanks', 'thank you', 'bye', 'goodbye', 'see you',
        'ok', 'okay', 'yes', 'no', 'cool', 'nice', 'great',
        'lol', 'haha', 'lmao', '😊', '👍', '❤️'
    ]
    
    # Clean and normalize the input
    normalized_input = user_prompt.lower().strip()
    print(f"[VALIDATION] Normalized input: '{normalized_input}'")
    
    # Check if the entire input is just a casual phrase
    if normalized_input in casual_patterns:
        print("[VALIDATION] ❌ Blocked: Matches casual pattern")
        return False
    
    # Check for database-related keywords (for all queries)
    database_keywords = [
        'select', 'table', 'database', 'query', 'data', 'show', 'get', 'list',
        'find', 'retrieve', 'fetch', 'count', 'sum', 'average', 'total',
        'customer', 'client', 'project', 'employee', 'company', 'industry',
        'record', 'row', 'column', 'report', 'statistics', 'where', 'how many',
        'department', 'salary', 'paid', 'sales', 'order', 'product', 'supplier',
        'invoice', 'purchase', 'warehouse', 'inventory', 'quality', 'production'
    ]
    
    has_db_keyword = any(keyword in normalized_input for keyword in database_keywords)
    
    # For very short inputs without keywords, block immediately
    if len(normalized_input.split()) <= 3 and not has_db_keyword:
        print("[VALIDATION] ❌ Blocked: Short input with no database keywords")
        return False
    
    # If it has database keywords, allow it (skip AI validation)
    if has_db_keyword:
        print(f"[VALIDATION] ✓ Database keyword found - allowing query")
        return True
    
    # For more complex queries, use AI validation
    url = "https://api.openai.com/v1/chat/completions"
    api_key = os.getenv('OPENAI_API_KEY')
    
    validation_prompt = f"""
    Determine if the following user input is a request for database/SQL query or data retrieval.
    
    User input: "{user_prompt}"
    
    Respond with ONLY "YES" if it's asking for:
    - Database queries or data retrieval
    - Information from tables or records
    - Reports, statistics, or analysis from database
    - Any question that requires SQL to answer
    
    Respond with ONLY "NO" if it's:
    - General greetings or casual conversation
    - Questions unrelated to database
    - Random text or gibberish
    - General knowledge questions not related to the database schema
    
    Answer with only YES or NO.
    """
    
    try:
        payload = {
            "model": "gpt-4-turbo-preview",
            "messages": [
                {"role": "system", "content": "You are a strict classifier. Respond only with YES or NO. Only respond YES if the query clearly requires database access."},
                {"role": "user", "content": validation_prompt}
            ],
            "max_tokens": 10,
            "temperature": 0
        }

        headers = {
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json"
        }

        response = requests.post(url, json=payload, headers=headers)

        if response.status_code == 200:
            answer = response.json()["choices"][0]["message"]["content"].strip().upper()
            is_valid = answer == "YES"
            print(f"[VALIDATION] AI Response: {answer} -> {'✓ Allowed' if is_valid else '❌ Blocked'}")
            return is_valid
        else:
            # If AI validation fails, be conservative and block it
            print(f"[VALIDATION] ❌ Blocked: AI validation failed with status {response.status_code}")
            return False
    except Exception as e:
        print(f"[VALIDATION] ❌ Blocked: Validation error - {e}")
        # If validation fails, be conservative and block it
        return False

# SQL Query Validation and Security
def validate_sql_query(sql_query):
    """
    Validate SQL query for security threats and ensure only SELECT operations are allowed.
    Returns: (is_valid: bool, error_message: str or None)
    """
    print(f"\n[SQL VALIDATION] Checking query: {sql_query[:100]}...")
    
    # Remove comments and normalize whitespace
    query_clean = re.sub(r'--.*$', '', sql_query, flags=re.MULTILINE)
    query_clean = re.sub(r'/\*.*?\*/', '', query_clean, flags=re.DOTALL)
    query_clean = ' '.join(query_clean.split()).upper()
    
    # Check for multiple statements (SQL injection attempt)
    if ';' in query_clean.rstrip(';'):
        print("[SQL VALIDATION] ❌ Blocked: Multiple statements detected")
        return False, "Multiple SQL statements are not allowed. Only single SELECT queries are permitted."
    
    # Define prohibited SQL keywords and operations
    dangerous_keywords = [
        'DROP', 'DELETE', 'TRUNCATE', 'ALTER', 'CREATE', 'INSERT', 
        'UPDATE', 'REPLACE', 'EXEC', 'EXECUTE', 'MERGE', 'GRANT',
        'REVOKE', 'SHUTDOWN', 'KILL', 'XP_', 'SP_', 'BACKUP',
        'RESTORE', 'ATTACH', 'DETACH'
    ]
    
    # Check for dangerous operations
    for keyword in dangerous_keywords:
        # Use word boundaries to match whole words only
        pattern = r'\b' + re.escape(keyword) + r'\b'
        if re.search(pattern, query_clean):
            print(f"[SQL VALIDATION] ❌ Blocked: Dangerous keyword '{keyword}' detected")
            return False, f"Query contains prohibited operation ({keyword}). Only SELECT queries are allowed for data retrieval."
    
    # Ensure query starts with SELECT
    if not query_clean.strip().startswith('SELECT'):
        print("[SQL VALIDATION] ❌ Blocked: Query does not start with SELECT")
        return False, "Only SELECT queries are allowed. Please request data retrieval operations only."
    
    # Check for suspicious patterns (potential SQL injection)
    suspicious_patterns = [
        r'UNION\s+SELECT',  # UNION-based injection
        r'INTO\s+(OUTFILE|DUMPFILE)',  # File operations
        r'LOAD_FILE',  # File reading
        r'BENCHMARK\s*\(',  # DOS attack
        r'SLEEP\s*\(',  # Time-based injection
        r'WAITFOR\s+DELAY',  # Time delay
    ]
    
    for pattern in suspicious_patterns:
        if re.search(pattern, query_clean):
            print(f"[SQL VALIDATION] ❌ Blocked: Suspicious pattern detected: {pattern}")
            return False, "Query contains suspicious patterns that are not allowed."
    
    print("[SQL VALIDATION] ✓ Query validated successfully")
    return True, None

# Query Logging
def log_query(user_prompt, sql_query, status, error=None):
    """
    Log all SQL queries for security monitoring and audit trail.
    """
    try:
        log_file = os.path.join(script_dir, 'query_log.txt')
        timestamp = datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        
        with open(log_file, 'a', encoding='utf-8') as f:
            f.write(f"\n{'='*80}\n")
            f.write(f"Timestamp: {timestamp}\n")
            f.write(f"User Prompt: {user_prompt}\n")
            f.write(f"Generated SQL: {sql_query}\n")
            f.write(f"Status: {status}\n")
            if error:
                f.write(f"Error: {error}\n")
    except Exception as e:
        print(f"[LOGGING] Warning: Failed to log query - {e}")

# Get SQL Query from OpenAI
def get_sql_query_from_ai(prompt):
    url = "https://api.openai.com/v1/chat/completions"
    api_key = os.getenv('OPENAI_API_KEY')
    
    try:
        payload = {
            "model": "gpt-4-turbo-preview",
            "messages": [
                {"role": "system", "content": "You are a SQL query generator. Return only the SQL query."},
                {"role": "user", "content": prompt}
            ],
            "max_tokens": 1600,
            "temperature": 0
        }

        headers = {
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json"
        }

        response = requests.post(url, json=payload, headers=headers)

        if response.status_code == 200:
            sql_query = response.json()["choices"][0]["message"]["content"].strip()
            
            # Remove markdown code block formatting
            if sql_query.startswith("```"):
                sql_query = sql_query.split("\n", 1)[1] if "\n" in sql_query else sql_query[3:]
                if sql_query.endswith("```"):
                    sql_query = sql_query.rsplit("```", 1)[0]
                sql_query = sql_query.strip()
            
            return sql_query
        else:
            return None
    except Exception as e:
        print(f"AI query error: {e}")
        return None

# Execute SQL Query
def execute_query(query, conn):
    try:
        cursor = conn.cursor()
        print(f"[EXECUTE] Executing SQL: {query}")
        cursor.execute(query)
        
        # Limit results to prevent massive data dumps
        results = cursor.fetchmany(MAX_ROWS)
        total_fetched = len(results)
        
        # Check if there are more rows (for warning message)
        try:
            extra_row = cursor.fetchone()
            has_more = extra_row is not None
        except:
            has_more = False

        # Get column names
        columns = [column[0] for column in cursor.description]

        # Convert results to list of dictionaries with proper type handling
        data = []
        for row in results:
            row_dict = {}
            for idx, value in enumerate(row):
                col_name = columns[idx]
                # Convert non-JSON-serializable types to strings
                if value is None:
                    row_dict[col_name] = None
                elif hasattr(value, 'isoformat'):  # datetime, date, time objects
                    row_dict[col_name] = value.isoformat()
                elif isinstance(value, (bytes, bytearray)):
                    row_dict[col_name] = value.decode('utf-8', errors='ignore')
                else:
                    row_dict[col_name] = value
            data.append(row_dict)

        result = {"success": True, "data": data, "columns": columns, "row_count": total_fetched}
        
        # Add warning if results were limited
        if has_more:
            result["warning"] = f"Results limited to {MAX_ROWS} rows. Please refine your query for more specific results."
            print(f"[SECURITY] Query returned more than {MAX_ROWS} rows. Results truncated.")
        
        return result

    except pyodbc.Error as e:
        error_message = str(e)
        print(f"[EXECUTE ERROR] SQL execution failed: {error_message}")
        print(f"[EXECUTE ERROR] Query was: {query}")
        return {"success": False, "error": error_message}

# API Routes
@app.route('/api/query', methods=['POST'])
def process_query():
    try:
        data = request.json
        user_prompt = data.get('query', '')
        
        if not user_prompt:
            return jsonify({"error": "Query is required"}), 400

        # Validate if the question is database-related
        is_valid = is_database_related_question(user_prompt)
        print(f"[API] Validation result: {is_valid}")
        
        if not is_valid:
            print("[API] ❌ Rejecting non-database query")
            return jsonify({
                "error": "I am a Text-to-SQL query generator. I can only help with database queries and data retrieval. Please ask questions related to the database."
            }), 400
        
        print("[API] ✓ Proceeding with database query")
        print(f"[API] Using HYBRID RAG + AGENT approach")

        # Connect to database
        conn = connect_to_db()
        if not conn:
            return jsonify({"error": "Failed to connect to database"}), 500

        # === RAG: Retrieve relevant context ===
        print("[RAG] Retrieving relevant context...")
        rag_context = rag_system.retrieve_context(user_prompt, top_k=3)
        
        # === AGENT: Execute workflow with reasoning and error correction ===
        success, result, sql_query = sql_agent.execute_agent_workflow(
            user_question=user_prompt,
            rag_context=rag_context,
            full_schema=full_schema,
            execute_query_func=lambda q: execute_query(q, conn),
            validate_sql_func=validate_sql_query
        )
        
        conn.close()
        
        if success:
            # Store successful query in RAG for future reference
            row_count = result.get("row_count", len(result.get("data", [])))
            rag_system.store_successful_query(user_prompt, sql_query, row_count)
            
            log_query(user_prompt, sql_query, "SUCCESS")
            response_data = {
                "success": True,
                "query": sql_query,
                "data": result["data"],
                "columns": result["columns"],
                "row_count": row_count,
                "method": "RAG + Agent"  # Indicate hybrid approach was used
            }
            if "warning" in result:
                response_data["warning"] = result["warning"]
            return jsonify(response_data)
        else:
            error_message = result.get("error", "Unknown error")
            log_query(user_prompt, sql_query or "N/A", "ERROR", error_message)
            return jsonify({
                "success": False,
                "query": sql_query,
                "error": error_message
            })

    except Exception as e:
        print(f"[API] Exception: {str(e)}")
        return jsonify({"error": str(e)}), 500

@app.route('/api/health', methods=['GET'])
def health_check():
    return jsonify({"status": "ok"})

@app.route('/api/rag/stats', methods=['GET'])
def rag_stats():
    """Get RAG system statistics"""
    try:
        schema_count = rag_system.schema_collection.count()
        query_count = rag_system.query_collection.count()
        return jsonify({
            "schemas_indexed": schema_count,
            "queries_stored": query_count,
            "status": "active"
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/api/rag/clear', methods=['POST'])
def clear_rag():
    """Clear stored queries (for testing)"""
    try:
        rag_system.clear_queries()
        return jsonify({"message": "Query history cleared"})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    import logging
    import sys
    
    # Suppress Flask development server warning
    cli = sys.modules['flask.cli']
    cli.show_server_banner = lambda *x: None
    
    # Configure logging to show only essential messages
    log = logging.getLogger('werkzeug')
    log.setLevel(logging.ERROR)
    
    print("\n")
    print("=" * 60)
    print("  ✅ Backend Server Running - HYBRID RAG + AGENT MODE")
    print("  🌐 http://127.0.0.1:5000")
    print("  🧠 RAG System: Active")
    print("  🤖 Agent System: Active")
    print("  Press CTRL+C to quit")
    print("=" * 60)
    print("\n")
    
    app.run(debug=False, port=5000, use_reloader=False)
