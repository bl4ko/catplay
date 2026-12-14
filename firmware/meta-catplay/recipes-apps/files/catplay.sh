#!/bin/sh

### BEGIN INIT INFO
# Provides:          catplay
# Required-Start:    $syslog $local_fs messagebus
# Required-Stop:     
# Default-Start:     2 3 4 5
# Default-Stop:      0 1 6
# Short-Description: CatPlay service
# Description:       CarPlay headunit daemon
### END INIT INFO

catplay_bin=/usr/bin/catplay_c2a
pidfile=/var/run/catplay.pid
logfile=/var/log/catplay.log

case "$1" in
    supervise)
        stopping=no
        trap 'rm -f "$pidfile"' EXIT
        trap 'stopping=yes' TERM INT
        export CATPLAY_SUPERVISED=1
        for delay in 2 4 8 0; do
            [ "$stopping" = no ] || exit 0
            "$catplay_bin" >>"$logfile" 2>&1 &
            child=$!
            if [ "$stopping" = no ]; then
                wait "$child"
                result=$?
            fi
            if [ "$stopping" = yes ]; then
                kill "$child" 2>/dev/null || true
                wait "$child" 2>/dev/null
                exit 0
            fi
            [ "$result" -ne 0 ] || exit 0
            if [ "$delay" -eq 0 ]; then
                echo "CatPlay exited with status $result, retry limit reached" >>"$logfile"
                exit "$result"
            fi
            echo "CatPlay exited with status $result, retrying in ${delay}s" >>"$logfile"
            sleep "$delay" &
            wait "$!"
        done
        ;;
    start)
        exec start-stop-daemon -S -q -b -m -p "$pidfile" -a /bin/sh -- "$0" supervise
        ;;
    stop)
        [ -f "$pidfile" ] || exit 0
        start-stop-daemon -K -q -p "$pidfile" || exit 1
        for _ in 1 2 3; do
            [ -f "$pidfile" ] || exit 0
            sleep 1
        done
        [ ! -f "$pidfile" ] || exit 1
        ;;
    restart)
        "$0" stop && exec "$0" start
        exit 1
        ;;
    reload)
        printf 'Reloading catplay: '
        # SIGHUP maybe
        echo "......................."
        ;;
    status)
        exec start-stop-daemon -K -s 0 -q -p "$pidfile"
        ;;
    *)
        echo "Usage: /etc/init.d/catplay {start|stop|restart|reload|status}" >&2
        exit 1
        ;;
esac

exit 0
