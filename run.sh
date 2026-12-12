#!/usr/bin/env bash
# Build and run Advent of Code 2016 solutions, checking them against known answers.
# Usage: ./run.sh [day ...]   (default: every dayNN.bhop present)
# Reads inputs/2016/dayNN.txt; checks against answers-2016.txt when it exists.
set -u
root=$(cd "$(dirname "$0")" && pwd)
bhopc="$root/bhop/bootstrap/build/bhopc"
mkdir -p "$root/build"
cd "$root/2016"
days=("$@")
if [ ${#days[@]} -eq 0 ]; then
    for f in day??.bhop; do days+=("${f:3:2}"); done
fi
pass=0; fail=0; unchecked=0
for d in "${days[@]}"; do
    n=$(printf %02d "$((10#$d))")
    if ! "$bhopc" build --opt=3 "day$n.bhop" -o "$root/build/day$n"; then
        echo "day$n: BUILD FAILED"; fail=$((fail + 1)); continue
    fi
    start=$(date +%s.%N)
    got=$("$root/build/day$n" "$root/inputs/2016/day$n.txt" | tr '\n' ' ' | sed 's/ $//')
    secs=$(echo "$(date +%s.%N) - $start" | bc)
    want=$(grep -s "^day$n:" "$root/answers-2016.txt" | cut -d: -f2)
    if [ -z "$want" ]; then
        printf 'day%s: --    %-40s %6.2fs\n' "$n" "$got" "$secs"; unchecked=$((unchecked + 1))
    elif [ "$got" = "$want" ]; then
        printf 'day%s: ok    %-40s %6.2fs\n' "$n" "$got" "$secs"; pass=$((pass + 1))
    else
        printf 'day%s: WRONG got [%s] want [%s] %6.2fs\n' "$n" "$got" "$want" "$secs"; fail=$((fail + 1))
    fi
done
echo "passed $pass, failed $fail, unchecked $unchecked"
[ "$fail" -eq 0 ]
