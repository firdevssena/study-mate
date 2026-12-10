#!/bin/zsh
# Dev only: screenshots app routes in the simulator.
#   tool/dev_tabs.sh / /together /stats /settings  -> /tmp/th2/tab_<n>.png and /tmp/th2/tabs.png
cd "$(dirname "$0")/.." || exit 1
SIM=${SIM:-80FF9BE4-9B20-4DD0-9CBD-199320D87AD9}
mkdir -p /tmp/th2
n=0
for route in "$@"; do
  n=$((n + 1))
  xcrun simctl terminate $SIM app.studymate.studyMate >/dev/null 2>&1
  flutter run -d $SIM --route "$route" > /tmp/th2/run.log 2>&1 &
  pid=$!
  for i in {1..80}; do grep -q "Flutter run key commands\|rror:" /tmp/th2/run.log && break; sleep 4; done
  grep -i "rror:" /tmp/th2/run.log | head -3
  sleep 7
  xcrun simctl io $SIM screenshot /tmp/th2/tab_$n.png >/dev/null 2>&1
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
done
python3 - $n <<'EOF'
import sys
from PIL import Image
n = int(sys.argv[1])
ims = [Image.open(f'/tmp/th2/tab_{i}.png') for i in range(1, n + 1)]
w, h = ims[0].width // 3, ims[0].height // 3
o = Image.new('RGB', (w * len(ims), h))
for i, im in enumerate(ims):
    o.paste(im.resize((w, h)), (i * w, 0))
o.save('/tmp/th2/tabs.png')
EOF
