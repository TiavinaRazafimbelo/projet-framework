@echo off
setlocal

echo === Compilation du framework ===
call mvn -f framework\pom.xml clean package
if errorlevel 1 (
    echo ❌ Erreur lors de la compilation du framework
    pause
    exit /b 1
)

echo === Copie du framework.jar dans test\WEB-INF\lib ===
if not exist test\src\main\webapp\WEB-INF\lib mkdir test\src\main\webapp\WEB-INF\lib
copy /Y framework\target\framework.jar test\src\main\webapp\WEB-INF\lib\
if errorlevel 1 (
    echo ❌ Erreur lors de la copie du JAR
    pause
    exit /b 1
)

echo === Compilation du projet test ===
call mvn -f test\pom.xml clean package
if errorlevel 1 (
    echo ❌ Erreur lors de la compilation du projet test
    pause
    exit /b 1
)

echo === Déploiement dans Tomcat ===
if not defined CATALINA_HOME (
    echo ❌ La variable CATALINA_HOME n'est pas définie !
    pause
    exit /b 1
)

set WAR_FILE=test\target\test-1.0-SNAPSHOT.war

if not exist "%WAR_FILE%" (
    echo ❌ Fichier WAR introuvable : %WAR_FILE%
    pause
    exit /b 1
)

copy /Y "%WAR_FILE%" "%CATALINA_HOME%\webapps\test.war"
if errorlevel 1 (
    echo ❌ Erreur lors du déploiement
    pause
    exit /b 1
)

echo === Démarrage de Tomcat ===
call "%CATALINA_HOME%\bin\startup.bat"

echo ✅ Déploiement et démarrage de Tomcat terminés avec succès !
pause
endlocal
