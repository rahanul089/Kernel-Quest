#!/usr/bin/env bash
# round_robin.sh — Round Robin with quantum QUANTUM (>=1). Tie: lower PID at arrival.

rr_run() {
  local q="${QUANTUM:-1}"
  if (( q < 1 )); then echo "ERROR: quantum must be >=1" >&2; return 1; fi
  local i j
  local -a rem=(); for ((i=0;i<N;i++)); do rem[i]="${BT[i]}"; done
  local -a queue=()
  local time=0 completed=0; IDLE_TIME=0; MAKESPAN=0
  GANTT_START=(); GANTT_END=(); GANTT_PID=(); local g=0

  local -a arrive=(); for ((i=0;i<N;i++)); do arrive+=("$i"); done
  for ((i=0;i<N;i++)); do
    for ((j=i+1;j<N;j++)); do
      local a="${arrive[$i]}" b="${arrive[$j]}"
      if (( AT[a] > AT[b] )) || (( AT[a] == AT[b] && PID[a] > PID[b] )); then
        arrive[i]="$b"; arrive[j]="$a"
      fi
    done
  done

  local ai=0
  while (( ai < N )) && (( AT[${arrive[$ai]}] <= time )); do
    queue+=("${arrive[$ai]}"); ai=$((ai+1))
  done

  while (( completed < N )); do
    if (( ${#queue[@]} == 0 )); then
      local nxt="${arrive[$ai]}"
      GANTT_START[g]="$time"; GANTT_END[g]="${AT[$nxt]}"; GANTT_PID[g]="IDLE"; g=$((g+1))
      IDLE_TIME=$(( IDLE_TIME + AT[nxt] - time )); time="${AT[$nxt]}"
      while (( ai < N )) && (( AT[${arrive[$ai]}] <= time )); do
        queue+=("${arrive[$ai]}"); ai=$((ai+1))
      done
      continue
    fi
    local idx="${queue[0]}"; queue=("${queue[@]:1}")
    local run=$(( rem[idx] < q ? rem[idx] : q ))
    local start="$time"; time=$(( time + run )); rem[idx]=$(( rem[idx] - run ))
    GANTT_START[g]="$start"; GANTT_END[g]="$time"; GANTT_PID[g]="${PID[idx]}"; g=$((g+1))
    while (( ai < N )) && (( AT[${arrive[$ai]}] <= time )); do
      queue+=("${arrive[$ai]}"); ai=$((ai+1))
    done
    if (( rem[idx] > 0 )); then
      queue+=("$idx")
    else
      CT[idx]="$time"; TAT[idx]=$(( CT[idx] - AT[idx] )); WT[idx]=$(( TAT[idx] - BT[idx] ))
      completed=$((completed+1))
    fi
  done
  MAKESPAN="$time"
  local sum_tat=0 sum_wt=0
  for ((i=0;i<N;i++)); do sum_tat=$((sum_tat+TAT[i])); sum_wt=$((sum_wt+WT[i])); done
  AVG_TAT="$(safe_avg "$sum_tat" "$N")"; AVG_WT="$(safe_avg "$sum_wt" "$N")"
  GANTT_COUNT=$g
}
rr_display() {
  gantt
  printf 'Quantum: %s  Avg TAT: %s  Avg WT: %s  Idle: %s  Makespan: %s\n' \
    "$QUANTUM" "$AVG_TAT" "$AVG_WT" "$IDLE_TIME" "$MAKESPAN"
}
