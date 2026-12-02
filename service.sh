#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 3
done

# Nonaktifkan perekam layar bawaan Infinix agar tidak memakan RAM/overlay
pm disable-user --user 0 com.transsion.screenrecorder >/dev/null 2>&1

ACTIVE=0

while true; do
    # Deteksi otomatis khusus saat SC Discord aktif
    if dumpsys media_projection | grep -q "com.discord"; then
        if [ "$ACTIVE" -eq 0 ]; then
            ACTIVE=1
            settings put system min_refresh_rate 120.00001
            settings put system peak_refresh_rate 120.00001
            settings put system tran_refresh_mode 120
            settings put system tran_need_recovery_refresh_mode 120
            SF_PID=$(pidof surfaceflinger)
            [ -n "$SF_PID" ] && renice -n -10 -p "$SF_PID"
        fi
    else
        # Kembalikan ke Auto jika SC Discord & Rekam Modul sudah berhenti
        if [ "$ACTIVE" -eq 1 ] && [ ! -f "/data/local/tmp/elpatron_rec.pid" ]; then
            ACTIVE=0
            settings put system min_refresh_rate 60.0
            settings put system peak_refresh_rate 120.00001
            settings put system tran_refresh_mode 10000
            settings put system tran_need_recovery_refresh_mode 10000
        fi
    fi
    sleep 2
done
