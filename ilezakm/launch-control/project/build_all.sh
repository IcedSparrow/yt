#!/usr/bin/env bash
# Buduje wszystkie wersje filmu. Użycie: ./build_all.sh <plik_lektora.mp3> <katalog_wyjściowy>
set -euo pipefail
VO="$1"; OUT="$2"; TMP="${TMPDIR:-/tmp}/ilezakm_build"; mkdir -p "$OUT" "$TMP"
cd "$(dirname "$0")"
python3 audio/sfx.py "$TMP/sfx.npy"
python3 audio/mix.py "$VO" "$TMP/sfx.npy" "$TMP"
python3 make_srt.py "$OUT/LaunchControl_IleZaKm.srt"
ENC=(-c:v libx264 -profile:v high -preset slow -b:v 20M -maxrate 25M -bufsize 40M -pix_fmt yuv420p
     -color_primaries bt709 -color_trc bt709 -colorspace bt709 -r 30 -c:a aac -b:a 320k -ar 48000 -movflags +faststart)
mux() { ffmpeg -v error -y -i "$1" -i "$2" -map 0:v -map 1:a "${ENC[@]}" -t 88.85 "$3"; }
node render.mjs --out "$TMP/v_main.mp4"
node render.mjs --out "$TMP/v_nocap.mp4" --nocap
mux "$TMP/v_main.mp4"  "$TMP/mix_full.wav"       "$OUT/LaunchControl_IleZaKm_FINAL_1080x1920.mp4"
mux "$TMP/v_main.mp4"  "$TMP/mix_voice_only.wav" "$OUT/LaunchControl_IleZaKm_bez_SFX_1080x1920.mp4"
mux "$TMP/v_nocap.mp4" "$TMP/mix_full.wav"       "$OUT/LaunchControl_IleZaKm_bez_napisow_1080x1920.mp4"
mkdir -p "$OUT/hooki" "$OUT/okladki"
for H in H1 H2 H3; do
  node render.mjs --out "$TMP/h_$H.mp4" --hook $H --from 0 --to 4 --workers 2
  ffmpeg -v error -y -i "$TMP/h_$H.mp4" -i "$TMP/mix_full.wav" -map 0:v -map 1:a "${ENC[@]}" -t 4 -af "afade=t=out:st=3.85:d=0.15" "$OUT/hooki/Hook_$H.mp4"
done
node render.mjs --out "$TMP/cov_H3" --stills 1.2 --hook H3 --nocap --noprogress --cover
node render.mjs --out "$TMP/cov_H1" --stills 1.5 --hook H1 --nocap --noprogress --cover
node render.mjs --out "$TMP/cov_H2" --stills 1.5 --hook H2 --nocap --noprogress --cover
cp "$TMP/cov_H3/t1.20.png" "$OUT/okladki/Okladka_1_LaunchControl_niszczy_skrzynie.png"
cp "$TMP/cov_H1/t1.50.png" "$OUT/okladki/Okladka_2_kilka_sekund_tysiace_zl.png"
cp "$TMP/cov_H2/t1.50.png" "$OUT/okladki/Okladka_3_samochod_pamieta_start.png"
if [ "${MASTER4K:-1}" = 1 ]; then
  node render.mjs --out "$TMP/v_4k.mp4" --s 2 --crf 12
  ffmpeg -v error -y -i "$TMP/v_4k.mp4" -i "$TMP/mix_full.wav" -map 0:v -map 1:a -c:v libx264 -profile:v high -level 5.2 -preset slow -b:v 60M -maxrate 75M -bufsize 120M \
    -pix_fmt yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 320k -ar 48000 -movflags +faststart -t 88.85 "$OUT/LaunchControl_IleZaKm_MASTER_2160x3840.mp4"
fi
echo BUILD_OK
