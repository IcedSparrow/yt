#!/usr/bin/env bash
# Pełny build: audio → render → mux wszystkich wersji, hooków A/B/C i okładek.
set -euo pipefail
cd "$(dirname "$0")"
D=145.02; HK=5.5; N=Stuka_Ci_dwumasa_IleZaKm; TMP=/tmp/ilezakm_dwm; OUT=../export
mkdir -p $TMP $OUT
python3 prep.py >/dev/null
python3 audio/build_audio.py assets/vo.mp3 $TMP
python3 make_srt.py $OUT/$N.srt
[ -f $TMP/v_main.mp4 ] || node render.mjs --out $TMP/v_main.mp4 --to $D
[ -f $TMP/v_nocap.mp4 ] || node render.mjs --out $TMP/v_nocap.mp4 --to $D --nocap
mux() { ffmpeg -v error -y -i "$1" -i "$2" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 320k -ar 48000 -t "$3" -movflags +faststart "$4"; }
mux $TMP/v_main.mp4 $TMP/mix_final.wav $D $OUT/${N}_FINAL.mp4
mux $TMP/v_main.mp4 $TMP/mix_sfx.wav $D $OUT/${N}_wersja2_SFX.mp4
mux $TMP/v_main.mp4 $TMP/mix_voice_only.wav $D $OUT/${N}_tylko_lektor.mp4
mux $TMP/v_nocap.mp4 $TMP/mix_final.wav $D $OUT/${N}_bez_napisow.mp4
for H in A B C; do
  [ -f $TMP/v_hook$H.mp4 ] || node render.mjs --out $TMP/v_hook$H.mp4 --to $HK --hook $H
  ffmpeg -v error -y -i $TMP/v_hook$H.mp4 -i $TMP/mix_final.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 320k -t $HK \
    -af "afade=t=out:st=$(echo "$HK-0.25" | bc):d=0.25" -movflags +faststart $OUT/${N}_hook_$H.mp4
  CT=$(case $H in A) echo 0;; B) echo 4.7;; C) echo 2;; esac)
  node render.mjs --out $TMP/cov$H --hook $H --nocap --stills $CT && cp $TMP/cov$H/t$(printf %.2f $CT).png $OUT/${N}_okladka_hook_$H.png
done
cp $TMP/mix_final.wav $OUT/${N}_audio_final.wav; cp $TMP/mix_sfx.wav $OUT/${N}_audio_SFX.wav; cp $TMP/sfx_cues.json $OUT/sfx_cues.json
echo OK
