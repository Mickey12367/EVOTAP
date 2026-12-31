#!/usr/bin/env bash
# Sequential software rendering, Linux with five CPUs and a running X display.
set -eu
export LP_NUM_THREADS=2
for project in "$1" "$2"; do
 (
  cd "$project"
  export XDG_DATA_HOME=$(mktemp -d)
  mkdir -p build/pair
  taskset -c 2,3 godot --audio-driver Dummy -s tests/session5.gd -- --demo > build/pair/E.log 2>&1
  cp build/E5.json build/pair/E.json
  taskset -c 2,3 godot --audio-driver Dummy -s tests/grid7.gd -- --demo 31 >build/pair/G.log 2>&1
  sed 's/in range(40)/in range(10)/;s/in range(20)/in range(3)/' tests/web4.py >build/pair/probe.py
  PYTHONPATH=tests taskset -c 0,1,4 python -u build/pair/probe.py >build/pair/F.log 2>&1
  cp build/f/report.json build/pair/F.json
 )
done
