@echo off
REM Start Spring Boot backend in a new window
start "Spring Boot" cmd /k "cd /d %~dp0 && mvnw.cmd spring-boot:run"
REM Start React/Vite frontend in a new window
start "Frontend" cmd /k "cd /d %~dp0\frontend\my-app && npm run dev"
REM Open the browser to the frontend URL
start "" "http://localhost:5173"
