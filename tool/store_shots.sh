#!/bin/zsh
# Dev only: screenshots app routes in the simulator for the store frames.
#   tool/store_shots.sh /focus /stats ...   -> /tmp/th2/route_<n>.png (n = 1, 2, ...)
#   SHOT_LOCALE=en tool/store_shots.sh ...   shows the app in that language
cd "$(dirname "$0")/.." || exit 1
SIM=${SIM:-80FF9BE4-9B20-4DD0-9CBD-199320D87AD9}
mkdir -p /tmp/th2
xcrun simctl status_bar $SIM override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 >/dev/null 2>&1
n=0
for r in "$@"; do
  n=$((n + 1))
  xcrun simctl terminate $SIM app.studymate.studyMate >/dev/null 2>&1
  flutter run -d $SIM --route "$r" ${SHOT_LOCALE:+--dart-define=SHOT_LOCALE=$SHOT_LOCALE} > /tmp/th2/run.log 2>&1 &
  pid=$!
  for i in {1..80}; do grep -q "Flutter run key commands\|rror:" /tmp/th2/run.log && break; sleep 4; done
  grep -i "rror:" /tmp/th2/run.log | head -3
  sleep 10
  xcrun simctl io $SIM screenshot /tmp/th2/route_$n.png >/dev/null 2>&1
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
done
echo done
