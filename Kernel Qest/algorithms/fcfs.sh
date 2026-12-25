#!/usr/bin/env bash
# fcfs.sh — First-Come First-Served (non-preemptive).

fcfs_run() {
  local i j
  local -a order=(); for ((i=0;i<N;i++)); do order+=("$i"); done
  for ((i=0;i<N;i++)); do
    for ((j=i+1;j<N;j++)); do
      local a="${order[$i]}" b="${order[$j]}"
      if (( AT[a] > AT[b] )) || (( AT[a] == AT[b] && PID[a] > PID[b] )); then
        order[i]="$b"; order[j]="$a"
      fi
    done
  done
  local time=0; IDLE_TIME=0; MAKESPAN=0
  GANTT_START=(); GANTT_END=(); GANTT_PID=(); local g=0
  local idx
  for idx in "${order[@]}"; do
    if (( time < AT[idx] )); then
      GANTT_START[g]="$time"; GANTT_END[g]="${AT[idx]}"; GANTT_PID[g]="IDLE"; g=$((g+1))
      IDLE_TIME=$(( IDLE_TIME + AT[idx] - time )); time="${AT[idx]}"
    fi
    local start="$time"; time=$(( time + BT[idx] ))
    CT[idx]="$time"; TAT[idx]=$(( CT[idx] - AT[idx] )); WT[idx]=$(( TAT[idx] - BT[idx] ))
    GANTT_START[g]="$start"; GANTT_END[g]="$time"; GANTT_PID[g]="${PID[idx]}"; g=$((g+1))
  done
  MAKESPAN="$time"
  local sum_tat=0 sum_wt=0
  for ((i=0;i<N;i++)); do sum_tat=$((sum_tat+TAT[i])); sum_wt=$((sum_wt+WT[i])); done
  AVG_TAT="$(safe_avg "$sum_tat" "$N")"; AVG_WT="$(safe_avg "$sum_wt" "$N")"
  GANTT_COUNT=$g
}
fcfs_display() {
  gantt
  printf 'Avg TAT: %s  Avg WT: %s  Idle: %s  Makespan: %s\n' \
    "$AVG_TAT" "$AVG_WT" "$IDLE_TIME" "$MAKESPAN"
}
