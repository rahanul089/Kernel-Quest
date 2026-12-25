#!/usr/bin/env bash
# priority.sh — Non-preemptive priority. Lower number = higher priority. Tie: lower PID.

priority_run() {
  local i
  local -a done=(); for ((i=0;i<N;i++)); do done+=("0"); done
  local time=0 completed=0; IDLE_TIME=0; MAKESPAN=0
  GANTT_START=(); GANTT_END=(); GANTT_PID=(); local g=0
  while (( completed < N )); do
    local best=-1
    for ((i=0;i<N;i++)); do
      (( done[i] == 1 )) && continue; (( AT[i] > time )) && continue
      if (( best == -1 )); then best=$i
      elif (( PRI[i] < PRI[best] )) || (( PRI[i] == PRI[best] && PID[i] < PID[best] )); then best=$i; fi
    done
    if (( best == -1 )); then
      local nxt=-1
      for ((i=0;i<N;i++)); do
        (( done[i] == 1 )) && continue
        if (( nxt == -1 || AT[i] < AT[nxt] )); then nxt=$i; fi
      done
      GANTT_START[g]="$time"; GANTT_END[g]="${AT[nxt]}"; GANTT_PID[g]="IDLE"; g=$((g+1))
      IDLE_TIME=$(( IDLE_TIME + AT[nxt] - time )); time="${AT[nxt]}"; continue
    fi
    local start="$time"; time=$(( time + BT[best] ))
    CT[best]="$time"; TAT[best]=$(( CT[best] - AT[best] )); WT[best]=$(( TAT[best] - BT[best] ))
    GANTT_START[g]="$start"; GANTT_END[g]="$time"; GANTT_PID[g]="${PID[best]}"; g=$((g+1))
    done[best]=1; completed=$((completed+1))
  done
  MAKESPAN="$time"
  local sum_tat=0 sum_wt=0
  for ((i=0;i<N;i++)); do sum_tat=$((sum_tat+TAT[i])); sum_wt=$((sum_wt+WT[i])); done
  AVG_TAT="$(safe_avg "$sum_tat" "$N")"; AVG_WT="$(safe_avg "$sum_wt" "$N")"
  GANTT_COUNT=$g
}
priority_display() {
  gantt
  printf 'Avg TAT: %s  Avg WT: %s  Idle: %s  Makespan: %s\n' \
    "$AVG_TAT" "$AVG_WT" "$IDLE_TIME" "$MAKESPAN"
}
