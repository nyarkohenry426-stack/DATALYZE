@echo off
title Datalyze
color 0B
echo.
echo  ██████╗  █████╗ ████████╗ █████╗ ██╗  ██╗   ██╗███████╗███████╗
echo  ██╔══██╗██╔══██╗╚══██╔══╝██╔══██╗██║  ╚██╗ ██╔╝╚════██║██╔════╝
echo  ██║  ██║███████║   ██║   ███████║██║   ╚████╔╝     ██╔╝█████╗
echo  ██║  ██║██╔══██║   ██║   ██╔══██║██║    ╚██╔╝     ██╔╝ ██╔══╝
echo  ██████╔╝██║  ██║   ██║   ██║  ██║███████╗██║      ██║  ███████╗
echo  ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝      ╚═╝  ╚══════╝
echo.
echo  Starting Datalyze...
echo.

cd /d "%~dp0"

:: Check Python
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Please install Python 3.10+ from python.org
    pause
    exit /b 1
)

:: Check Node
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js not found. Please install from nodejs.org
    pause
    exit /b 1
)

:: Backend setup
echo [1/4] Setting up backend...
cd backend
if not exist venv (
    python -m venv venv
    call venv\Scripts\activate
    pip install -r requirements.txt -q
    pip install pandasql -q
) else (
    call venv\Scripts\activate
)

:: Copy env if missing
if not exist .env (
    copy .env.example .env >nul
    echo [INFO] Created .env from template. Edit backend\.env to customise.
)

echo [2/4] Starting backend on http://localhost:5000 ...
start "Datalyze Backend" /min cmd /c "venv\Scripts\python app.py"
cd ..

:: Frontend setup
echo [3/4] Setting up frontend...
cd frontend
if not exist node_modules (
    echo Installing frontend packages (first run only)...
    call npm install --silent
)

echo [4/4] Starting frontend on http://localhost:5173 ...
start "Datalyze Frontend" /min cmd /c "npm run dev"
cd ..

:: Wait for backend
echo.
echo  Waiting for services to start...
timeout /t 4 /nobreak >nul

:: Open browser
start http://localhost:5173

echo.
echo  ✅ Datalyze is running!
echo     Web app  → http://localhost:5173
echo     API      → http://localhost:5000
echo.
echo  Close this window or press any key to stop both services.
echo.
pause >nul

:: Cleanup
taskkill /f /fi "WINDOWTITLE eq Datalyze Backend*" >nul 2>&1
taskkill /f /fi "WINDOWTITLE eq Datalyze Frontend*" >nul 2>&1
echo Services stopped. Goodbye!
