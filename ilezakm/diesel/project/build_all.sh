#!/usr/bin/env bash
# Buduje wszystkie wersje filmu „Jak działa silnik diesla”. Użycie: ./build_all.sh <lektor.mp3> <katalog_wyjściowy>
set -euo pipefail
VO="$1"; OUT="$2"; TMP="${TMPDIR:-/tmp}/ilezakm_diesel"; mkdir -p "$OUT" "$TMP"
cd "$(dirname "$0")"
D=87.55; N=Diesel_IleZaKm
python3 audio/sfx.py "$TMP/sfx.npy"
python3 audio/mix.py "$VO" "$TMP/sfx.npy" "$TMP"
python3 make_srt.py "$OUT/$N.srt"
ENC=(-c:v libx264 -profile:v high -preset slow -b:v 20M -maxrate 25M -bufsize 40M -pix_fmt yuv420p
     -color_primaries bt709 -color_trc bt709 -colorspace bt709 -r 30 -c:a aac -b:a 320k -ar 48000 -movflags +faststart)
mux() { ffmpeg -v error -y -i "$1" -i "$2" -map 0:v -map 1:a "${ENC[@]}" -t $D "$3"; }
[ -f "$TMP/v_main.mp4" ] && [ "${REUSE:-0}" = 1 ] || node render.mjs --out "$TMP/v_main.mp4"
node render.mjs --out "$TMP/v_nocap.mp4" --nocap
mux "$TMP/v_main.mp4"  "$TMP/mix_full.wav"       "$OUT/${N}_FINAL_1080x1920.mp4"
mux "$TMP/v_main.mp4"  "$TMP/mix_music.wav"      "$OUT/${N}_FINAL_z_muzyka_1080x1920.mp4"
mux "$TMP/v_main.mp4"  "$TMP/mix_voice_only.wav" "$OUT/${N}_bez_SFX_1080x1920.mp4"
mux "$TMP/v_nocap.mp4" "$TMP/mix_full.wav"       "$OUT/${N}_bez_napisow_1080x1920.mp4"
mkdir -p "$OUT/hooki" "$OUT/okladki"
for H in A B C; do
  node render.mjs --out "$TMP/h_$H.mp4" --hook $H --from 0 --to 4 --workers 2
  A_IN="$TMP/mix_full.wav"; [ $H = B ] && A_IN="$TMP/mix_voice_only.wav"
  ffmpeg -v error -y -i "$TMP/h_$H.mp4" -i "$A_IN" -map 0:v -map 1:a "${ENC[@]}" -t 4 -af "afade=t=out:st=3.85:d=0.15" "$OUT/hooki/Hook_$H.mp4"
done
node render.mjs --out "$TMP/cov_A" --stills 2.2 --hook A --nocap --noprogress --cover
node render.mjs --out "$TMP/cov_B" --stills 2.8 --hook B --nocap --noprogress --cover
node render.mjs --out "$TMP/cov_C" --stills 2.0 --hook C --nocap --noprogress --cover
cp "$TMP/cov_A/t2.20.png" "$OUT/okladki/Okladka_A_bez_iskry.png"
cp "$TMP/cov_B/t2.80.png" "$OUT/okladki/Okladka_B_ponad_500C.png"
cp "$TMP/cov_C/t2.00.png" "$OUT/okladki/Okladka_C_benzyna_vs_diesel.png"
if [ "${MASTER4K:-1}" = 1 ]; then
  node render.mjs --out "$TMP/v_4k.mp4" --s 2 --crf 12
  ffmpeg -v error -y -i "$TMP/v_4k.mp4" -i "$TMP/mix_full.wav" -map 0:v -map 1:a -c:v libx264 -profile:v high -level 5.2 -preset slow -b:v 60M -maxrate 75M -bufsize 120M \
    -pix_fmt yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 320k -ar 48000 -movflags +faststart -t $D "$OUT/${N}_MASTER_2160x3840.mp4"
fi
echo BUILD_OK
