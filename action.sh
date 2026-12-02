#!/system/bin/sh
OUT_DIR="/sdcard/Movies/ElpatronRec"
PID_FILE="/data/local/tmp/elpatron_rec.pid"
mkdir -p "$OUT_DIR"

if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    kill -SIGINT $(cat "$PID_FILE")
    rm -f "$PID_FILE"

    # Kembalikan refresh rate ke Auto (hemat baterai)
    settings put system min_refresh_rate 60.0
    settings put system peak_refresh_rate 120.00001
    settings put system tran_refresh_mode 10000
    settings put system tran_need_recovery_refresh_mode 10000

    # Kirim notifikasi berhenti & getar 1x
    cmd notification post -S bigtext -t "Elpatron GameRec" "elpatron_rec_tag" "Rekaman STOP! Tersimpan di Movies/ElpatronRec (Layar Auto Hz)" >/dev/null 2>&1
    cmd vibrator vibrate 80 >/dev/null 2>&1
    echo "[✓] Rekaman STOP! Tersimpan di: $OUT_DIR"
else
    # Kunci layar ke 120Hz & prioritaskan render
    settings put system min_refresh_rate 120.00001
    settings put system peak_refresh_rate 120.00001
    settings put system tran_refresh_mode 120
    settings put system tran_need_recovery_refresh_mode 120
    SF_PID=$(pidof surfaceflinger)
    [ -n "$SF_PID" ] && renice -n -10 -p "$SF_PID"

    FILE_NAME="Game_$(date +%Y%m%d_%H%M%S).mp4"
    nice -n 19 screenrecord --size 720x1624 --bit-rate 6000000 "$OUT_DIR/$FILE_NAME" > /dev/null 2>&1 &
    echo $! > "$PID_FILE"

    # Kirim notifikasi mulai & getar 2x
    cmd notification post -S bigtext -t "Elpatron GameRec" "elpatron_rec_tag" "● MEREKAM ($FILE_NAME) — Layar Terkunci 120Hz!" >/dev/null 2>&1
    cmd vibrator vibrate 60 >/dev/null 2>&1
    echo "[●] Rekaman START ($FILE_NAME) — Layar terkunci di 120Hz!"
fi
