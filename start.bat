@echo off
echo Starting Text to SQL Chatbot...
echo.

echo [1/2] Starting Flask Backend...
start cmd /k "cd Backend && python api.py"

timeout /t 3 /nobreak >nul

echo [2/2] Starting React Frontend...
start cmd /k "cd Frontend && npm start"

echo.
echo Application is starting!
echo Backend: http://localhost:5000
echo Frontend: http://localhost:3000
echo.
echo Press any key to exit...
pause >nul
