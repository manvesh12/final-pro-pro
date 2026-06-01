@echo off
echo ===================================================
echo     DSR Portal - One Click Start Script
echo ===================================================
echo.

:: Automatically find the downloaded JDK 17 inside the .jdk folder
set "LOCAL_JDK="
if exist "%~dp0.jdk" (
    for /d %%F in ("%~dp0.jdk\*") do (
        if exist "%%~dpnxF\bin\java.exe" set "LOCAL_JDK=%%~dpnxF"
    )
)

if not "%LOCAL_JDK%"=="" (
    echo NOTE: Found Local Java 17! Using it automatically to avoid Java 25 issues.
    set "JAVA_HOME=%LOCAL_JDK%"
    set "PATH=%LOCAL_JDK%\bin;%PATH%"
) else (
    echo NOTE: No local Java 17 found yet. Using system default.
)

echo.
echo NOTE: Starting Docker services (PostgreSQL, Redis, MinIO)...
cd dsr-backend
docker-compose up -d
cd ..
echo Docker services are running!
echo.

echo [1/2] Starting Spring Boot Backend...
:: This opens a new terminal window for the backend
start "DSR Backend" cmd /k "set JAVA_HOME=%JAVA_HOME% && set PATH=%PATH% && cd dsr-backend && echo Starting Backend... && mvnw spring-boot:run"

echo [2/2] Re-building and Starting Frontend Server...
start "DSR Frontend" cmd /k "cd iit-pro-1-main && echo Building Templates... && node build.js && echo Starting Local Server... && npx http-server -p 5500 -c-1 -o"

echo.
echo Both services have been launched in separate windows!
echo - Backend will run on http://localhost:8080
echo - Frontend will automatically open in your browser at http://localhost:5500
echo.
pause
