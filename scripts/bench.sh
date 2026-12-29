#!/bin/zsh
# Measures the built app: size, the time a frame takes, start-up, and what it costs to leave open.
# Opens a window for about 25 seconds; leave it alone meanwhile. Usage: scripts/app.sh && scripts/bench.sh
cd "${0:A:h}/.."
root=$PWD vein=$PWD/build/Vein.app/Contents/MacOS/Vein
[ -x $vein ] || { echo "run scripts/app.sh first"; exit 1; }
[ -x .toolchain/blood ] && export PATH=$PWD/.toolchain:$PATH
export VEIN_CLAUDE=$root/tests/stub/claude
tmp=$(mktemp -d); export VEIN_HOME=$tmp/home; mkdir -p $tmp/home $tmp/long $tmp/vein
trap 'rm -rf $tmp' EXIT
echo "size      app $(du -sk build/Vein.app | cut -f1) KB, zipped $(ditto -c -k --keepParent build/Vein.app $tmp/v.zip; echo $(($(stat -f %z $tmp/v.zip) / 1024))) KB"

# Vein's own source, twice over, as one long file. Painting only; the GPU's part comes on top.
{ echo "namespace long"; for k in 1 2; do cat src/*.blood | grep -v '^namespace '; done } > $tmp/long/long.blood
print -l "wait 500" "open long.blood 9000 5" "wait 500" "bench 300" > $tmp/bench
echo "frame     in a file of $(wc -l < $tmp/long/long.blood | tr -d ' ') lines"
$vein $tmp/long --script $tmp/bench 2>&1 | sed -n 's/^bench /          /p'

# From launch to the turn after the first frame, in a real window; the middle of 5.
print -l "cmd none" "absent zzzz" > $tmp/start
zmodload zsh/datetime
ms=()
for k in {1..5}; do t=$EPOCHREALTIME; $vein $tmp/long --script $tmp/start --live 2>&1 | read -r line; ms+=($(( (EPOCHREALTIME - t) * 1000 ))); done
ms=(${(on)ms})
echo "start     ${ms[3]%.*} ms"

# This project in a real window, once everything has been read.
cp -R src package.blood package.lock $tmp/vein/
$vein $tmp/vein >/dev/null 2>&1 & pid=$!
cpu() { ps -o cputime= -p $pid | awk -F'[:.]' '{print ($(NF-2) * 60 + $(NF-1)) * 100 + $NF}'; }
sleep 15; a=$(cpu); sleep 8; b=$(cpu)
printf "idle      %.1f%% CPU, " $(( (b - a) / 8.0 ))
echo "$(footprint $pid | sed -n 's/.*phys_footprint: //p') of memory, $(footprint $pid | sed -n 's/.*phys_footprint_peak: //p') at most"
kill $pid; wait $pid 2>/dev/null
exit 0
