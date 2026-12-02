#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

# Optimasi prioritas SurfaceFlinger & Media Codec agar SC Discord / Record tidak drop FPS
SF_PID=$(pidof surfaceflinger)
[ -n "$SF_PID" ] && renice -n -10 -p "$SF_PID"

MEDIA_PID=$(pidof media.hwcodec)
[ -n "$MEDIA_PID" ] && renice -n -5 -p "$MEDIA_PID"
