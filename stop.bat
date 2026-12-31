@echo off
if not defined CATALINA_HOME set "CATALINA_HOME=C:\tomcat"
call "%CATALINA_HOME%\bin\shutdown.bat"
