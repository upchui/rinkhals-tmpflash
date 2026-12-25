#!/bin/sh
# Run on your computer: ./install.sh PRINTER_IP
set -e
[ -n "$1" ] || { echo "Usage: $0 PRINTER_IP" >&2; exit 1; }
cd "$(dirname "$0")"
tar cf - 90-tmpflash | ssh "root@$1" '
    set -e
    D=/useremain/home/rinkhals/apps
    mkdir -p $D
    tar xf - -C $D
    chmod +x $D/90-tmpflash/app.sh
    touch $D/90-tmpflash/.enabled
    $D/90-tmpflash/app.sh start
    $D/90-tmpflash/app.sh status
'
echo "If the status is \"started\", reboot the printer while it is not printing."
