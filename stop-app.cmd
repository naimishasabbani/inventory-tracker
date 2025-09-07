@echo off
REM Stop Spring Boot backend (port 8081)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :8081') do (
    if not %%a==0 (
        echo Stopping Spring Boot backend (PID %%a)
        taskkill /PID %%a /F
    )
)
REM Stop React/Vite frontend (port 5173)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5173') do (
    if not %%a==0 (
        echo Stopping React/Vite frontend (PID %%a)
        taskkill /PID %%a /F
    )
)
