"""
RAG (Retrieval-Augmented Generation) System for Text-to-SQL
Stores and retrieves relevant schema info and query examples
"""

import chromadb
from chromadb.config import Settings
import os
import json
from sentence_transformers import SentenceTransformer

class RAGSystem:
    def __init__(self, db_path="./chroma_db"):
        """Initialize RAG system with ChromaDB and embedding model"""
        # Use PersistentClient to save data to disk
        self.client = chromadb.PersistentClient(
            path=db_path,
            settings=Settings(anonymized_telemetry=False)
        )
        
        # Use lightweight embedding model
        self.embedding_model = SentenceTransformer('all-MiniLM-L6-v2')
        
        # Get or create collections
        self.schema_collection = self._get_or_create_collection("schema_info")
        self.query_collection = self._get_or_create_collection("successful_queries")
        
        print("[RAG] System initialized")
    
    def _get_or_create_collection(self, name):
        """Get existing collection or create new one"""
        try:
            return self.client.get_collection(name)
        except:
            return self.client.create_collection(name)
    
    def index_schema(self, schema_text, table_descriptions=None):
        """Index database schema for retrieval"""
        # Split schema into table chunks
        tables = self._parse_schema_tables(schema_text)
        
        documents = []
        metadatas = []
        ids = []
        
        for i, (table_name, table_schema) in enumerate(tables.items()):
            doc = f"Table: {table_name}\n{table_schema}"
            if table_descriptions and table_name in table_descriptions:
                doc += f"\nDescription: {table_descriptions[table_name]}"
            
            documents.append(doc)
            metadatas.append({"type": "schema", "table": table_name})
            ids.append(f"schema_{i}")
        
        if documents:
            self.schema_collection.add(
                documents=documents,
                metadatas=metadatas,
                ids=ids
            )
            print(f"[RAG] Indexed {len(documents)} schema tables")
    
    def _parse_schema_tables(self, schema_text):
        """Parse schema text into individual tables"""
        tables = {}
        current_table = None
        current_content = []
        
        for line in schema_text.split('\n'):
            if 'CREATE TABLE' in line.upper():
                if current_table:
                    tables[current_table] = '\n'.join(current_content)
                # Extract table name
                parts = line.split('TABLE')
                if len(parts) > 1:
                    table_part = parts[1].strip()
                    # Handle different formats
                    if '(' in table_part:
                        current_table = table_part.split('(')[0].strip()
                    else:
                        current_table = table_part.split()[0].strip()
                    current_table = current_table.replace('[', '').replace(']', '').replace('dbo.', '')
                current_content = [line]
            elif current_table:
                current_content.append(line)
        
        if current_table:
            tables[current_table] = '\n'.join(current_content)
        
        return tables
    
    def store_successful_query(self, user_question, sql_query, result_count):
        """Store successful query for future reference"""
        try:
            # Create document with question and SQL
            doc = f"Question: {user_question}\nSQL: {sql_query}\nResults: {result_count} rows"
            
            # Generate unique ID
            query_id = f"query_{hash(user_question + sql_query)}"
            
            # Check if already exists
            existing = self.query_collection.get(ids=[query_id])
            if existing['ids']:
                return  # Already stored
            
            self.query_collection.add(
                documents=[doc],
                metadatas=[{
                    "question": user_question,
                    "sql": sql_query,
                    "result_count": result_count
                }],
                ids=[query_id]
            )
            print(f"[RAG] Stored successful query: {user_question[:50]}...")
        except Exception as e:
            print(f"[RAG] Error storing query: {e}")
    
    def retrieve_context(self, user_question, top_k=3):
        """Retrieve relevant context for user question"""
        context = {
            "relevant_schemas": [],
            "similar_queries": []
        }
        
        try:
            # Search schema collection
            schema_results = self.schema_collection.query(
                query_texts=[user_question],
                n_results=min(top_k, self.schema_collection.count())
            )
            
            if schema_results['documents']:
                context["relevant_schemas"] = schema_results['documents'][0]
            
            # Search query collection
            if self.query_collection.count() > 0:
                query_results = self.query_collection.query(
                    query_texts=[user_question],
                    n_results=min(top_k, self.query_collection.count())
                )
                
                if query_results['metadatas']:
                    for metadata in query_results['metadatas'][0]:
                        context["similar_queries"].append({
                            "question": metadata.get("question", ""),
                            "sql": metadata.get("sql", "")
                        })
            
            print(f"[RAG] Retrieved {len(context['relevant_schemas'])} schemas, {len(context['similar_queries'])} similar queries")
        except Exception as e:
            print(f"[RAG] Retrieval error: {e}")
        
        return context
    
    def clear_queries(self):
        """Clear stored queries (for testing/maintenance)"""
        try:
            self.client.delete_collection("successful_queries")
            self.query_collection = self.client.create_collection("successful_queries")
            print("[RAG] Cleared query collection")
        except:
            pass
