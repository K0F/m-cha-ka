#!/bin/bash
# =============================================================================
# Recipe: 3-minute layered video composition (michacka)
# =============================================================================
# Tool       ~/src/michacka (generative composition driver)
# Style      day      (dawn -> midday peak -> night dissolve), part 1 of arc
# Length     1 movement x 180 s  (= 3 min total)
# Seed       20260518  (same seed => identical plan and mix)
# Audio      generative mix: 41 recordings (~/recordings) + 1 ambient field bed
#            rendered through tj, mastered with --master subtle
# Video      36 sources reused from the video folder (below), fast-cut montage:
#            - 90 segments x 2.0 s  (--vidcut 2.0)
#            - base clip full frame + 2 inset clips (--vidlayers 2) in random
#              corners at 70% opacity, layered with the ffmpeg overlay filter
#            - 932x576 px @ 50 fps, sources scaled to fit, pillarbox/letterbox
#              bars added where the aspect differs
#            - hard cuts only, no transitions (fast montage)
# Output     <prefix>_vids.edl     video overlay plan (per-segment recipe)
#            <prefix>_vids.mp4     3-min overlay muxed with the mix audio
#            <prefix>_mix.{wav,flac,mp3}
# Reproduce  just run this script again.
# =============================================================================

set -euo pipefail

VIDEO_FOLDER=/run/media/kof/kof17/2026/videos
POOL=/tmp/michacka_pool3min
FIELD_DIR=/tmp/michacka_fld
CONF=/tmp/michacka_vids.conf
OUT=/tmp/michacka_compose_3min

STYLE=day
SEED=20260518
LEN=180          # seconds, one movement => 3 min
VIDCUT=2.0       # seconds per cut of the montage
VIDLAYERS=2      # overlay inset clips on top of the base clip
FPS=50
W=932
H=576

# --- 1. video pool: symlinks into the reused folder --------------------------
echo "== pool: $POOL"
rm -rf "$POOL"
mkdir -p "$POOL"
sources=(
  1.mp4 2.mp4 3.mp4 4.mp4 5.mp4 6.mp4 7.mp4
  aaa.mp4 blikacka.mp4 movie.mp4 panacek.mp4 pruplacKomorou.mp4
  livecoding_1730752307.mp4
  20260520_154218_diffrec.mp4 20260520_165459_diffrec.mp4
  20260521_011833_diffrec.mp4 20260521_015859_diffrec.mp4
  20260521_035430_diffrec.mp4 20260522_191038_diffrec.mp4
  20260523_075829_diffrec.mp4 20260523_122029_diffrec.mp4
  20260523_123128_diffrec.mp4 20260523_123401_diffrec.mp4
  20260523_123642_diffrec.mp4 20260523_124133_diffrec.mp4
  20260523_124223_diffrec.mp4 20260523_124320_diffrec.mp4
  "20260523_131223_:rec.mp4" "20260523_133125_:rec.mp4"
  random.mp4 random2.mp4 random3.mp4 vichr.mp4 vichr_neg.mp4
  joost_milos_kof_24.mp4
  AQN40bTIJwaVajbOr5G4rB1_aL2kqjVuOujFT6IggqvDW7BtvZTOgAnZ3doPSpShrT0ahvr6RGO4FErtH7B7VKOathIUrtgzwYwbLXpF_w.mp4
)
for f in "${sources[@]}"; do
  ln -s "$VIDEO_FOLDER/$f" "$POOL/$f"
done
echo "    ${#sources[@]} sources"

# --- 2. field-recording bed (ambient drone used by the mix) ----------------
echo "== field bed: $FIELD_DIR"
mkdir -p "$FIELD_DIR"
ffmpeg -v error -y -loglevel error \
  -f lavfi -i "anoisesrc=d=240:c=pink:r=44100:a=0.25" \
  -f lavfi -i "sine=frequency=55:duration=240" \
  -filter_complex "amix=inputs=2" -ar 44100 "$FIELD_DIR/env_bed.wav"

# --- 3. michacka conf -------------------------------------------------------
echo "== config: $CONF"
printf 'mus=%s/recordings\nfld=%s\nvid=%s\n' "$HOME" "$FIELD_DIR" "$POOL" > "$CONF"

# --- 4. run the composition --------------------------------------------------
echo "== running michacka (style=$STYLE seed=$SEED len=${LEN}s video overlay ${W}x${H}@${FPS}fps cut=${VIDCUT}s layers=$VIDLAYERS)"
cd "$(dirname "$0")"
MICHACKA_CONF="$CONF" ./michacka "$STYLE" "$SEED" --parts 1 --len "$LEN" \
  --video --vidlayers "$VIDLAYERS" --vidcut "$VIDCUT" \
  --no-slide --out "$OUT"

# --- 5. summary --------------------------------------------------------------
echo
echo "== done =="
ls -la "$OUT"* 2>/dev/null || true
MICHACKA_CONF="$CONF" ./michacka "$STYLE" "$SEED" --parts 1 --len "$LEN" \
  --video --no-slide --dry-run --out "$OUT.dry" >/dev/null 2>&1 || true
echo "reproduce: MICHACKA_CONF=$CONF ./michacka $STYLE $SEED --parts 1 --len $LEN --video --vidlayers $VIDLAYERS --vidcut $VIDCUT --no-slide --out $OUT"