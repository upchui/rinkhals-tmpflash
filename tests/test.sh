#!/bin/sh
# Usage: tests/test.sh path/to/Rinkhals/files/3-rinkhals/start.sh
set -e
APP=$(cd "$(dirname "$0")/.." && pwd)/90-tmpflash/app.sh
T=$(mktemp -d); trap 'rm -rf $T' EXIT
export RINKHALS_CURRENT=$T
cat > $T/tools.sh <<'X'
APP_STATUS_STARTED=started
APP_STATUS_STOPPED=stopped
report_status() { echo "$1"; }
X
cp "$1" $T/start.sh
[ "$(sh $APP status)" = stopped ]
sh $APP start; sh $APP start
[ "$(sh $APP status)" = started ]
[ "$(grep -c '# tmpflash$' $T/start.sh)" = 1 ]
sh -n $T/start.sh
# TMPDIR has to be set before the services are launched
[ "$(grep -n '# tmpflash$' $T/start.sh | cut -d: -f1)" -lt "$(grep -n '\./gklib -a' $T/start.sh | head -1 | cut -d: -f1)" ]
sh $APP stop
cmp "$1" $T/start.sh
echo unrelated > $T/start.sh
! sh $APP start > /dev/null
[ "$(cat $T/start.sh)" = unrelated ]
echo "All tests passed"
