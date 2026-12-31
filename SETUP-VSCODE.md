# VS Code setup (Windows)

## Extensions (Ctrl+Shift+X)
| Extension | ID | Needed |
|---|---|---|
| Extension Pack for Java | vscjava.vscode-java-pack | Yes |
| Community Server Connectors | redhat.vscode-community-server-connector | Optional (Servers view) |

## Java, Maven, Tomcat
Install JDK 17+, Maven, Tomcat 10.1 (extract to C:\tomcat).
In "Edit the system environment variables" set:
- JAVA_HOME = your JDK folder
- CATALINA_HOME = C:\tomcat
- Path: add Maven's bin folder
Reopen VS Code, then check: java -version, mvn -version

## PostgreSQL
1. In pgAdmin 4 create database skillbridge_v2.
2. Query Tool: run database/schema.sql once.
3. PowerShell: setx DB_PASSWORD "your-password"
   Only if different from the defaults: DB_USER (postgres), DB_URL (jdbc:postgresql://localhost:5432/skillbridge_v2)
4. Close all VS Code windows and open again.

The connection code is src/main/java/com/skillbridge/util/Db.java.
The PostgreSQL JDBC driver is downloaded by Maven (pom.xml).

## Run and test
- Open the SkillBridge-Java folder (File > Open Folder).
- Ctrl+Shift+B runs the app. Terminal > Run Task > Stop Tomcat stops it.
- After changing code: stop, then run again.
- Test: register, then in pgAdmin run  SELECT id, full_name, email, role FROM users;
  Your new user must appear.
- Backup: right-click skillbridge_v2 > Backup.

## Folder structure
SkillBridge-Java/
  .vscode/            extensions.json, tasks.json
  database/           schema.sql
  src/main/java/com/skillbridge/
    util/             Db.java
    dao/              UserDao.java
    service/          AuthService.java
    web/              AuthServlet.java, SecurityFilter.java
  src/main/webapp/
    index.jsp, error.html
    css/              app.css
    WEB-INF/          web.xml
      views/          login.jsp, register.jsp, dashboard.jsp
  pom.xml
  run.bat, stop.bat
  README.md, SETUP-VSCODE.md
  target/             created by the build
