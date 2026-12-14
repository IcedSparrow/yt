#!/usr/bin/env bash
# Buduje wszystkie wersje filmu „5 dźwięków samochodu”. Użycie: ./build_all.sh <lektor.mp3> <katalog_wyjściowy>
set -euo pipefail
VO="$1"; OUT="$(realpath -m "$2")"; TMP="${TMPDIR:-/tmp}/ilezakm_5dzw"; mkdir -p "$OUT" "$TMP"
cd "$(dirname "$0")"
D=91.98; N=5_dzwiekow_IleZaKm
# klatki klipów AI (nie są w repo)
for v in brake highway_wheel; do [ -f assets/frames/$v/150.jpg ] || { mkdir -p assets/frames/$v; ffmpeg -v error -y -i assets/ai/vid_$v.mp4 -vf fps=30 -q:v 3 assets/frames/$v/%03d.jpg; }; done
python3 audio/faults.py audio/faults waves.js
python3 audio/build_audio.py "$VO" "$TMP"
python3 make_srt.py "$OUT/$N.srt"
ENC=(-c:v libx264 -profile:v high -preset slow -b:v 20M -maxrate 25M -bufsize 40M -pix_fmt yuv420p
     -color_primaries bt709 -color_trc bt709 -colorspace bt709 -r 30 -c:a aac -b:a 320k -ar 48000 -movflags +faststart)
mux() { ffmpeg -v error -y -i "$1" -i "$2" -map 0:v -map 1:a "${ENC[@]}" -t $D "$3"; }
[ -f "$TMP/v_main.mp4" ] && [ "${REUSE:-0}" = 1 ] || node render.mjs --out "$TMP/v_main.mp4"
[ -f "$TMP/v_nocap.mp4" ] && [ "${REUSE:-0}" = 1 ] || node render.mjs --out "$TMP/v_nocap.mp4" --nocap
mux "$TMP/v_main.mp4"  "$TMP/mix_full.wav"       "$OUT/${N}_FINAL_1080x1920.mp4"
mux "$TMP/v_main.mp4"  "$TMP/mix_nomusic.wav"    "$OUT/${N}_bez_muzyki_z_usterkami_1080x1920.mp4"
mux "$TMP/v_main.mp4"  "$TMP/mix_voice_only.wav" "$OUT/${N}_tylko_lektor_1080x1920.mp4"
mux "$TMP/v_nocap.mp4" "$TMP/mix_full.wav"       "$OUT/${N}_bez_napisow_1080x1920.mp4"
mkdir -p "$OUT/hooki" "$OUT/okladki" "$OUT/dzwieki_usterek" "$OUT/audio"
for H in A B C; do
  node render.mjs --out "$TMP/h_$H.mp4" --hook $H --from 0 --to 4 --workers 2
  ffmpeg -v error -y -i "$TMP/h_$H.mp4" -i "$TMP/mix_full.wav" -map 0:v -map 1:a "${ENC[@]}" -t 4 -af "afade=t=out:st=3.8:d=0.2" "$OUT/hooki/Hook_$H.mp4"
  node render.mjs --out "$TMP/cov_$H" --stills 2.9 --hook $H --nocap --noprogress --cover
done
cp "$TMP/cov_A/t2.90.png" "$OUT/okladki/Okladka_A_5_dzwiekow.png"
cp "$TMP/cov_B/t2.90.png" "$OUT/okladki/Okladka_B_dzwieki_mechaniki.png"
cp "$TMP/cov_C/t2.90.png" "$OUT/okladki/Okladka_C_tysiace.png"
cp audio/faults/*.wav "$OUT/dzwieki_usterek/"
for f in mix_full mix_nomusic mix_voice_only; do cp "$TMP/$f.wav" "$OUT/audio/"; done
if [ "${MASTER4K:-1}" = 1 ]; then
  node render.mjs --out "$TMP/v_4k.mp4" --s 2 --crf 12
  ffmpeg -v error -y -i "$TMP/v_4k.mp4" -i "$TMP/mix_full.wav" -map 0:v -map 1:a -c:v libx264 -profile:v high -level 5.2 -preset slow -b:v 60M -maxrate 75M -bufsize 120M \
    -pix_fmt yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 320k -ar 48000 -movflags +faststart -t $D "$OUT/${N}_MASTER_2160x3840.mp4"
fi
echo BUILD_OK
