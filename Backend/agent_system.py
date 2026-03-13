"""
Agentic AI System for SQL Query Generation
Handles reasoning, validation, error correction, and multi-step tasks
"""

import requests
import os
from typing import Dict, Any, Optional

class SQLAgent:
    def __init__(self, openai_api_key):
        """Initialize SQL Agent"""
        self.api_key = openai_api_key
        self.api_url = "https://api.openai.com/v1/chat/completions"
        self.max_retries = 3
        print("[AGENT] SQL Agent initialized")
    
    def _call_llm(self, messages, temperature=0, max_tokens=1600):
        """Call OpenAI LLM"""
        try:
            payload = {
                "model": "gpt-4-turbo-preview",
                "messages": messages,
                "max_tokens": max_tokens,
                "temperature": temperature
            }
            
            headers = {
                "Authorization": f"Bearer {self.api_key}",
                "Content-Type": "application/json"
            }
            
            response = requests.post(self.api_url, json=payload, headers=headers)
            
            if response.status_code == 200:
                return response.json()["choices"][0]["message"]["content"].strip()
            else:
                print(f"[AGENT] LLM call failed: {response.status_code}")
                return None
        except Exception as e:
            print(f"[AGENT] Error calling LLM: {e}")
            return None
    
    def analyze_user_intent(self, user_question):
        """Analyze what the user is trying to achieve"""
        prompt = f"""Analyze this database query request and determine:
1. What data is being requested?
2. Which tables are likely involved?
3. Are there any ambiguities or missing information?

User question: "{user_question}"

Provide a brief analysis (2-3 sentences)."""
        
        messages = [
            {"role": "system", "content": "You are a SQL expert analyzing user requests."},
            {"role": "user", "content": prompt}
        ]
        
        analysis = self._call_llm(messages, temperature=0.3, max_tokens=200)
        print(f"[AGENT] Intent analysis: {analysis}")
        return analysis
    
    def generate_sql_with_context(self, user_question, rag_context, full_schema):
        """Generate SQL query using RAG context"""
        # Build enhanced prompt with RAG context
        prompt_parts = [
            f"Generate a SQL query for: {user_question}\n",
            "\n--- RELEVANT SCHEMA ---"
        ]
        
        # Add relevant schemas from RAG
        if rag_context["relevant_schemas"]:
            for schema in rag_context["relevant_schemas"][:2]:  # Top 2 schemas
                prompt_parts.append(schema)
        else:
            # Fallback to full schema if no RAG context
            prompt_parts.append(full_schema[:1500])  # Limit size
        
        # Add similar query examples from RAG
        if rag_context["similar_queries"]:
            prompt_parts.append("\n--- SIMILAR QUERY EXAMPLES ---")
            for i, example in enumerate(rag_context["similar_queries"][:2], 1):
                prompt_parts.append(f"\nExample {i}:")
                prompt_parts.append(f"Question: {example['question']}")
                prompt_parts.append(f"SQL: {example['sql']}")
        
        prompt_parts.append("\n--- INSTRUCTIONS ---")
        prompt_parts.append("Generate ONLY the SQL query. No explanations. No markdown.")
        prompt_parts.append("Ensure the query is valid SQL Server syntax.")
        
        full_prompt = "\n".join(prompt_parts)
        
        messages = [
            {"role": "system", "content": "You are a SQL query generator. Return only valid SQL queries."},
            {"role": "user", "content": full_prompt}
        ]
        
        sql_query = self._call_llm(messages)
        
        # Clean up response
        if sql_query:
            sql_query = self._clean_sql_response(sql_query)
            print(f"[AGENT] Generated SQL: {sql_query[:100]}...")
        
        return sql_query
    
    def _clean_sql_response(self, sql_text):
        """Remove markdown and extra formatting from SQL"""
        # Remove markdown code blocks
        if sql_text.startswith("```"):
            lines = sql_text.split("\n")
            sql_text = "\n".join(lines[1:-1]) if len(lines) > 2 else sql_text[3:]
        
        sql_text = sql_text.replace("```", "").strip()
        return sql_text
    
    def validate_sql_syntax(self, sql_query, schema):
        """Use AI to validate SQL syntax and logic"""
        prompt = f"""Analyze this SQL query for potential issues:

SQL Query:
{sql_query}

Available Schema (partial):
{schema[:800]}

Check for:
1. Syntax errors
2. Invalid table/column names
3. Missing JOIN conditions
4. Logic errors

Respond with:
- "VALID" if the query looks correct
- "INVALID: [reason]" if there are issues"""
        
        messages = [
            {"role": "system", "content": "You are a SQL validator. Be concise."},
            {"role": "user", "content": prompt}
        ]
        
        validation = self._call_llm(messages, max_tokens=300)
        
        is_valid = validation and validation.upper().startswith("VALID")
        print(f"[AGENT] Validation result: {validation}")
        
        return is_valid, validation
    
    def analyze_error_and_fix(self, user_question, sql_query, error_message, rag_context):
        """Analyze execution error and generate corrected query"""
        prompt = f"""The following SQL query failed. Analyze the error and provide a corrected query.

Original Question: {user_question}
Failed Query:
{sql_query}

Error Message:
{error_message}

Relevant Schema:
{rag_context['relevant_schemas'][0] if rag_context['relevant_schemas'] else 'No schema available'}

Instructions:
1. Identify what caused the error
2. Generate a corrected SQL query
3. Return ONLY the corrected SQL query, no explanations"""
        
        messages = [
            {"role": "system", "content": "You are a SQL debugging expert. Fix errors and return only the corrected query."},
            {"role": "user", "content": prompt}
        ]
        
        fixed_query = self._call_llm(messages)
        
        if fixed_query:
            fixed_query = self._clean_sql_response(fixed_query)
            print(f"[AGENT] Generated fix: {fixed_query[:100]}...")
        
        return fixed_query
    
    def should_ask_clarification(self, user_question, analysis):
        """Determine if we need to ask user for clarification"""
        # Simple heuristic: look for ambiguous terms
        ambiguous_terms = ['recent', 'best', 'top', 'popular', 'high', 'low']
        question_lower = user_question.lower()
        
        has_ambiguity = any(term in question_lower for term in ambiguous_terms)
        
        # Could enhance with AI analysis
        return has_ambiguity and 'ambiguous' in (analysis or '').lower()
    
    def execute_agent_workflow(self, user_question, rag_context, full_schema, execute_query_func, validate_sql_func):
        """
        Main agent workflow with reasoning and error correction
        
        Returns: tuple (success, result_dict, sql_query)
        """
        print(f"\n[AGENT] Starting workflow for: {user_question}")
        
        # Step 1: Analyze intent
        intent_analysis = self.analyze_user_intent(user_question)
        
        # Step 2: Generate SQL with RAG context
        sql_query = self.generate_sql_with_context(user_question, rag_context, full_schema)
        
        if not sql_query:
            return False, {"error": "Failed to generate SQL query"}, None
        
        # Step 3: Validate SQL (security check)
        is_secure, security_error = validate_sql_func(sql_query)
        if not is_secure:
            print(f"[AGENT] Security validation failed: {security_error}")
            return False, {"error": security_error, "query": sql_query}, sql_query
        
        # Step 4: Validate SQL syntax/logic with AI
        is_valid, validation_msg = self.validate_sql_syntax(sql_query, full_schema)
        if not is_valid:
            print(f"[AGENT] Syntax validation failed, attempting fix...")
            # Try to fix the issue
            sql_query = self.analyze_error_and_fix(
                user_question, 
                sql_query, 
                validation_msg, 
                rag_context
            )
            if not sql_query:
                return False, {"error": "Failed to generate valid SQL"}, None
        
        # Step 5: Execute with retry logic
        for attempt in range(self.max_retries):
            print(f"[AGENT] Execution attempt {attempt + 1}/{self.max_retries}")
            
            result = execute_query_func(sql_query)
            
            if result["success"]:
                print(f"[AGENT] ✓ Query executed successfully")
                return True, result, sql_query
            else:
                error_msg = result.get("error", "Unknown error")
                print(f"[AGENT] ✗ Execution failed: {error_msg}")
                
                if attempt < self.max_retries - 1:
                    # Try to fix the error
                    print(f"[AGENT] Attempting to fix error...")
                    fixed_query = self.analyze_error_and_fix(
                        user_question,
                        sql_query,
                        error_msg,
                        rag_context
                    )
                    
                    if fixed_query and fixed_query != sql_query:
                        sql_query = fixed_query
                        # Re-validate security
                        is_secure, security_error = validate_sql_func(sql_query)
                        if not is_secure:
                            return False, {"error": security_error, "query": sql_query}, sql_query
                    else:
                        break  # Can't fix, exit retry loop
                else:
                    # Final attempt failed
                    return False, result, sql_query
        
        return False, {"error": "Max retries exceeded"}, sql_query
