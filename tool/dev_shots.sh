#!/bin/zsh
# Dev only: screenshots the World screen of each theme in the simulator.
#   tool/dev_shots.sh town aquarium ...   -> /tmp/th2/shot_<theme>.png and /tmp/th2/shots.png
cd "$(dirname "$0")/.." || exit 1
SIM=${SIM:-80FF9BE4-9B20-4DD0-9CBD-199320D87AD9}
F=lib/features/world/presentation/world_screen.dart
mkdir -p /tmp/th2
cp $F /tmp/th2/world_screen.bak
python3 - "$F" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
hook = '''  @override // DEV-CYCLE
  void initState() { // DEV-CYCLE
    super.initState(); // DEV-CYCLE
    const ids = String.fromEnvironment('THEMES'); // DEV-CYCLE
    if (ids.isNotEmpty) _viewing = ids; // DEV-CYCLE
  } // DEV-CYCLE

  @override
  void dispose() {'''
s = s.replace('''  @override
  void dispose() {''', hook, 1)
open(p, 'w').write(s)
EOF
for th in "$@"; do
  xcrun simctl terminate $SIM app.studymate.studyMate >/dev/null 2>&1
  flutter run -d $SIM --route /world --dart-define=THEMES=$th > /tmp/th2/run.log 2>&1 &
  pid=$!
  for i in {1..80}; do grep -q "Flutter run key commands\|rror:" /tmp/th2/run.log && break; sleep 4; done
  grep -i "rror:" /tmp/th2/run.log | head -3
  sleep 9
  xcrun simctl io $SIM screenshot /tmp/th2/shot_$th.png >/dev/null 2>&1
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
done
cp /tmp/th2/world_screen.bak $F
python3 - "$@" <<'EOF'
import sys
from PIL import Image
ims = [Image.open(f'/tmp/th2/shot_{t}.png') for t in sys.argv[1:]]
w, h = ims[0].width // 3, ims[0].height // 3
o = Image.new('RGB', (w * len(ims), h))
for i, im in enumerate(ims):
    o.paste(im.resize((w, h)), (i * w, 0))
o.save('/tmp/th2/shots.png')
EOF
