#!/system/bin/sh
OUT_DIR="/sdcard/Movies/ElpatronRec"
PID_FILE="/data/local/tmp/elpatron_rec.pid"
mkdir -p "$OUT_DIR"

if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    kill -SIGINT $(cat "$PID_FILE")
    rm -f "$PID_FILE"
    echo "[✓] Rekaman berhenti! Tersimpan di: $OUT_DIR"
else
    FILE_NAME="Game_$(date +%Y%m%d_%H%M%S).mp4"
    nice -n 19 screenrecord --size 1280x720 --bit-rate 6000000 "$OUT_DIR/$FILE_NAME" > /dev/null 2>&1 &
    echo $! > "$PID_FILE"
    echo "[●] Merekam dimulai ($FILE_NAME)..."
    echo "    Buka game sekarang. Klik Action lagi untuk stop."
fi
