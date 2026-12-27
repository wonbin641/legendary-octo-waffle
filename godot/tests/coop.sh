#!/bin/bash
# 협동 played by the auto-player, two to four copies of the game at once on this computer (tests/coop.gd says how), and what they saw
# laid side by side (tests/coop_apart.py):   tests/coop.sh <stage> <how many> <seconds> <port> [more for all of them]
#   godot/tests/coop.sh 1 2 20 24707 --immortal          OUT=<a folder> to keep what each copy wrote
here=$(cd "$(dirname "$0")" && pwd); G=${GODOT:-godot}; st=$1; n=$2; secs=$3; port=$4; shift 4; O=${OUT:-$(mktemp -d)}; mkdir -p "$O"; L="$O/s$st-n$n-$port"
rm -f "$L"-*.json
run() { local m=$1; shift; mkdir -p "$O/home/$port-$m"; XDG_DATA_HOME="$O/home/$port-$m" timeout "${LIMIT:-$((secs + 75))}" $G ${HOW:---headless} --path "$here/.." res://tests/coop.tscn -- --me=$m --n=$n --stage=$st --secs=$secs --port=$port --log="$L-$m.json" "$@" > "$L-$m.txt" 2>&1 || echo "copy $m: exit $?"; }
for m in $(seq 0 $((n - 1))); do run $m "$@" & done; wait
grep -hE "SCRIPT ERROR|Parse Error|Compile Error|^ERROR" -A2 "$L"-*.txt | grep -v "^--" | sort | uniq -c | sort -rn | head -${ERRS:-14}
python3 "$here/coop_apart.py" "$L"-*.json
