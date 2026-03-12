# Backend - Text to SQL API

Flask REST API that converts natural language queries to SQL and executes them.

## Setup

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

2. **Configure environment variables:**
   - Edit `.env` file and add your OpenAI API key

3. **Configure database:**
   - Edit `config.ini` with your SQL Server credentials
   - Ensure `script123.sql` contains your database schema

4. **Run the server:**
   ```bash
   python api.py
   ```

The API will run on http://localhost:5000

## API Endpoints

### POST /api/query
Convert natural language to SQL and execute

**Request:**
```json
{
  "query": "Show all records from users table"
}
```

**Response:**
```json
{
  "success": true,
  "query": "SELECT * FROM users",
  "data": [...],
  "columns": [...]
}
```

### GET /api/health
Health check endpoint
