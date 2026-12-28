#!/system/bin/sh

# Wait until Android has finished booting.
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
done
sleep 2

# Apply the validated global immersive policy.
settings put global policy_control "immersive.full=*"

# HTC's home-screen mode switch can clear policy_control after boot.
# Check every 5 seconds and restore it if it has been cleared or changed.
while true; do
    sleep 5
    current=$(cmd settings get global policy_control)
    if [ "$current" != "immersive.full=*" ]; then
        settings put global policy_control "immersive.full=*"
    fi
done
