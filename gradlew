#!/usr/bin/env sh

###############################################################################
# Gradle start up script for UN*X
###############################################################################

# Add default JVM options here. You can also use JAVA_OPTS and GRADLE_OPTS to pass JVM options to this script.
DEFAULT_JVM_OPTS="-Xmx64m"

APP_NAME=Gradle
APP_BASE_NAME=`basename "$0"`

# Use the maximum available, or set MAX_FD != -1 to use that value.
MAX_FD=maximum

warn () {
    echo "$*" >&2
}

die () {
    echo
    echo "$*" >&2
    echo
    exit 1
}

# OS specific support.  $var _must_ be set to either true or false.
cygwin=false
msys=false
case "`uname`" in
    CYGWIN*) cygwin=true ;;
    MINGW*) msys=true ;;
esac

# Determine the Java command to use to start the JVM.
if [ -n "$JAVA_HOME" ] ; then
    if [ -x "$JAVA_HOME/bin/java" ] ; then
        JAVACMD="$JAVA_HOME/bin/java"
    else
        die "ERROR: JAVA_HOME is set to an invalid directory: $JAVA_HOME"
    fi
else
    JAVACMD=`which java`
    if [ -z "$JAVACMD" ] ; then
        die "ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH."
    fi
fi

# Increase the maximum file descriptors if we can.
if [ "$MAX_FD" != "-1" ] ; then
    MAX_FD_LIMIT=`ulimit -H -n`
    if [ $? -eq 0 ] ; then
        if [ "$MAX_FD_LIMIT" != "unlimited" ] ; then
            if [ "$MAX_FD" = "maximum" ] ; then
                MAX_FD=$MAX_FD_LIMIT
            fi
            ulimit -n $MAX_FD
        fi
    fi
fi

# For Cygwin, ensure paths are in UNIX format before anything is touched.
if $cygwin ; then
    [ -n "$JAVA_HOME" ] && JAVA_HOME=`cygpath --unix "$JAVA_HOME"`
    [ -n "$JAVACMD" ] && JAVACMD=`cygpath --unix "$JAVACMD"`
    [ -n "$CLASSPATH" ] && CLASSPATH=`cygpath --path --unix "$CLASSPATH"`
fi

# Determine the location of the Gradle home directory.
PRG="$0"
while [ -h "$PRG" ] ; do
    ls=`ls -ld "$PRG"`
    link=`expr "$ls" : '.*-> \(.*\)$'`
    if expr "$link" : '/.*' > /dev/null; then
        PRG="$link"
    else
        PRG=`dirname "$PRG"`"/$link"
    fi
done

GRADLE_HOME=`dirname "$PRG"`/..

# Add default JVM options from GRADLE_OPTS if not already set.
if [ -z "$DEFAULT_JVM_OPTS" ] ; then
    DEFAULT_JVM_OPTS="-Xmx64m"
fi

# Execute Gradle
exec "$JAVACMD" $DEFAULT_JVM_OPTS -classpath "$GRADLE_HOME/lib/gradle-launcher-7.0.jar" org.gradle.launcher.GradleMain "$@"
