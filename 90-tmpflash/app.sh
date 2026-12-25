#!/bin/sh
# Makes the Anycubic services unpack print files to /useremain/tmp (flash)
# instead of /tmp (RAM), by adding one line to Rinkhals' start.sh.
# Takes effect on the next boot.

CURRENT=${RINKHALS_CURRENT:-/useremain/rinkhals/.current}
. $CURRENT/tools.sh

S=$(realpath $CURRENT)/start.sh
LINE='mkdir -p /useremain/tmp; rm -f /useremain/tmp/plate_*.gcode; export TMPDIR=/useremain/tmp # tmpflash'

# start.sh can be running while this app starts, so it is never edited in
# place: a checked copy is moved over it.
replace() {
    if [ -s $S.new ] && sh -n $S.new; then
        chmod 755 $S.new
        mv $S.new $S
        sync
    else
        rm -f $S.new
        echo "Aborted, start.sh was not changed"
        return 1
    fi
}
status() {
    if grep -q '# tmpflash$' $S; then
        report_status $APP_STATUS_STARTED
    else
        report_status $APP_STATUS_STOPPED
    fi
}
start() {
    grep -q '# tmpflash$' $S && return
    if [ "$(grep -c '^cd /userdata/app/gk$' $S)" != "1" ]; then
        echo "Expected line not found in start.sh, nothing changed"
        return 1
    fi
    awk -v l="$LINE" '{print} /^cd \/userdata\/app\/gk$/{print l}' $S > $S.new
    replace
}
stop() {
    grep -q '# tmpflash$' $S || return 0
    grep -v '# tmpflash$' $S > $S.new
    replace
}

case "$1" in
    status) status ;;
    start) start ;;
    stop) stop ;;
    *) echo "Usage: $0 {status|start|stop}" >&2; exit 1 ;;
esac
