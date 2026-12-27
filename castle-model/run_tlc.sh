#!/usr/bin/env bash
# Run Java TLC on the clean CASTLE model and on each mutant.
# Usage: run_tlc.sh [clean|mutants|all]
set -uo pipefail
JAVA="$HOME/workspace/blood-deep-dive/tribunal-experiment/jre/bin/java"
JAR="$HOME/workspace/blood-deep-dive/tribunal-experiment/tla2tools.jar"
BASE="$HOME/workspace/grimoire-chapters/blood-tribunal/castle-model"
MODE="${1:-all}"

run_one() {
    local dir="$1" out="$2"
    ( cd "$dir" && timeout 7200 "$JAVA" -XX:+UseParallelGC -Xmx4g \
        -jar "$JAR" -workers 4 -seed 1920261605404760762 -fp 3 \
        -checkpoint 10 -config CASTLE.cfg CASTLE.tla ) > "$out" 2>&1
    echo "done: $out (exit $?)"
    rm -rf "$dir/states" "$dir"/*_TTrace_*.tla "$dir"/*_TTrace_*.bin
}

if [ "$MODE" = "clean" ] || [ "$MODE" = "all" ]; then
    run_one "$BASE" "$BASE/runs/clean.out"
fi
if [ "$MODE" = "mutants" ] || [ "$MODE" = "all" ]; then
    for d in "$BASE"/mutants/*/; do
        name="$(basename "$d")"
        run_one "$d" "$BASE/runs/mutant-$name.out"
    done
fi
