#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 3
done

ACTIVE=0

while true; do
    REC_RUN=$(settings get global screen_record_running)
    if [ "$REC_RUN" = "1" ] || dumpsys media_projection | grep -qE "com.discord|com.transsion.screenrecorder"; then
        if [ "$ACTIVE" -eq 0 ]; then
            ACTIVE=1
            # Kunci 120Hz Infinix & matikan animasi kapsul Island biar enteng
            settings put system min_refresh_rate 120.00001
            settings put system peak_refresh_rate 120.00001
            settings put system tran_refresh_mode 120
            settings put system tran_need_recovery_refresh_mode 120
            settings put global os_island_screen_recorder_switch 0

            # Prioritaskan layar game (SurfaceFlinger)
            SF_PID=$(pidof surfaceflinger)
            [ -n "$SF_PID" ] && renice -n -10 -p "$SF_PID"
        fi

        # Turunkan prioritas CPU & I/O penyimpanan perekam bawaan agar game tidak patah-patah
        REC_PID=$(pidof com.transsion.screenrecorder)
        if [ -n "$REC_PID" ]; then
            renice -n 19 -p "$REC_PID" >/dev/null 2>&1
            ionice -c 3 -p "$REC_PID" >/dev/null 2>&1
        fi
    else
        # Kembalikan semua pengaturan ke normal saat berhenti rekam / SC
        if [ "$ACTIVE" -eq 1 ] && [ ! -f "/data/local/tmp/elpatron_rec.pid" ]; then
            ACTIVE=0
            settings put system min_refresh_rate 60.0
            settings put system peak_refresh_rate 120.00001
            settings put system tran_refresh_mode 10000
            settings put system tran_need_recovery_refresh_mode 10000
            settings put global os_island_screen_recorder_switch 1
        fi
    fi
    sleep 1
done
