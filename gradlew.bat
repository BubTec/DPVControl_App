@echo off

@rem ------------------------------------------------------------------------------
@rem Gradle startup script for Windows
@rem ------------------------------------------------------------------------------

setlocal

set DIRNAME=%~dp0
if "%DIRNAME%" == "" set DIRNAME=.
set APP_BASE_NAME=%~n0

set DEFAULT_JVM_OPTS=-Xmx64m

set GRADLE_HOME=%DIRNAME%..\

set CLASSPATH=%GRADLE_HOME%\lib\gradle-launcher-7.0.jar

set JAVA_CMD=java
if defined JAVA_HOME set JAVA_CMD=%JAVA_HOME%\bin\java.exe

:execute
"%JAVA_CMD%" %DEFAULT_JVM_OPTS% -classpath "%CLASSPATH%" org.gradle.launcher.GradleMain %*
