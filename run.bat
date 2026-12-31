@echo off
cd /d "%~dp0"
if not defined CATALINA_HOME set "CATALINA_HOME=C:\tomcat"
if not exist "%CATALINA_HOME%\bin\startup.bat" (echo Tomcat not found. Set CATALINA_HOME. & pause & exit /b 1)
call mvn clean package || (pause & exit /b 1)
copy /y target\skillbridge.war "%CATALINA_HOME%\webapps\" || (pause & exit /b 1)
netstat -ano | findstr /r /c:":8080 .*LISTENING" >nul || call "%CATALINA_HOME%\bin\startup.bat"
timeout /t 8 >nul
start http://localhost:8080/skillbridge/
