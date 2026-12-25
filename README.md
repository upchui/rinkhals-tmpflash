# rinkhals-tmpflash

A small [Rinkhals](https://github.com/rinkhals-community/Rinkhals) app that stops the Anycubic Kobra 3 Max from freezing when you start a large print.

## The problem

When a print starts, the Anycubic software unpacks the G-code from the 3MF to `/tmp/plate_<random number>.gcode`, and it does so twice. On this printer `/tmp` is in RAM. It holds at most 106 MB, and the printer has about 213 MB of RAM in total and no swap.

An 83 MB G-code file therefore needs up to 166 MB when both copies exist at once. The RAM fills up within about 30 seconds and the printer locks up.

## Symptoms

- The printer freezes shortly after you send a large print
- Mainsail, SSH and the touchscreen stop responding, and Wi-Fi drops
- `top` shows almost no free memory, a very high load and `kswapd0` running

To confirm it, run this over SSH and then start a print:

```sh
while true; do
  echo "$(date +%T) $(awk '/MemAvailable/{printf "available: %d MB",$2/1024}' /proc/meminfo)"
  ls -la /tmp/plate_* /useremain/tmp/plate_* 2>/dev/null
  sleep 2
done
```

If `plate_*.gcode` files grow in `/tmp` while the available memory drops, this is your problem.

## The fix

The app adds one line to Rinkhals' `start.sh`, before the Anycubic services start:

```sh
mkdir -p /useremain/tmp; rm -f /useremain/tmp/plate_*.gcode; export TMPDIR=/useremain/tmp # tmpflash
```

The services then unpack to flash. Leftover files are removed at every boot.

Measured on the same printer:

| | Without the app | With the app |
|---|---|---|
| Location | `/tmp` (RAM) | `/useremain/tmp` (flash) |
| Available memory while unpacking | 120 MB down to 38 MB, then frozen | steady at 113 to 115 MB |

## Install

You need Rinkhals, SSH access, and free space on `/useremain` of at least twice your largest G-code file (`df -h /useremain`). Don't install during a print.

```sh
git clone https://github.com/upchui/rinkhals-tmpflash.git
cd rinkhals-tmpflash
./install.sh PRINTER_IP
```

The status must be `started`. Then **reboot the printer**, because the change only applies from the next boot.

To check it after the reboot, run this on the printer. It should print `TMPDIR=/useremain/tmp` twice:

```sh
for p in $(ps | grep -E '[g]kapi|[g]klib' | awk '{print $1}'); do
  tr '\0' '\n' < /proc/$p/environ | grep TMPDIR
done
```

## Uninstall

On the printer, then reboot:

```sh
/useremain/home/rinkhals/apps/90-tmpflash/app.sh stop
rm -rf /useremain/home/rinkhals/apps/90-tmpflash
```

## Good to know

- **After a Rinkhals update**, `start.sh` is new. The app adds its line again on the first boot, and it takes effect on the second.
- **Flash wear:** each print start writes the G-code file to flash twice.
- **If `start.sh` changes** so that the app can't find the right place, it changes nothing and says so.

## Tested with

| Printer | Firmware | Rinkhals |
|---|---|---|
| Kobra 3 Max | 2.5.3.4 | 20261214_01_test |

Tested on one printer so far. Other Kobra models may behave the same way but have not been tried.

To test the script against a Rinkhals version without a printer:

```sh
tests/test.sh path/to/Rinkhals/files/3-rinkhals/start.sh
```

## Disclaimer

Unofficial, not affiliated with Anycubic or the Rinkhals project. Use at your own risk.

## License

MIT
