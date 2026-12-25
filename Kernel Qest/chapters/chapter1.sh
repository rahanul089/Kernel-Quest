#!/usr/bin/env bash
# chapter1.sh — CPU scheduling.

ch1_coherence() {
  if (( MAKESPAN <= 0 )); then echo 100; return; fi
  local c
  c="$(awk -v i="$IDLE_TIME" -v m="$MAKESPAN" \
       'BEGIN{ printf "%d", 100 - int(100*i/m + 0.5) }')"
  (( c < 0 )) && c=0; (( c > 100 )) && c=100
  echo "$c"
}

chapter1_main() {
  chapter_intro 1
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 1: SYSTEM AWAKENING  $C_RESET"
  printf '\n'
  PID=(1 2 3 4); AT=(0 1 2 3); BT=(5 3 8 2); PRI=(2 1 4 3); N=4; QUANTUM=2
  printf '%sWorkload:%s\n' "$C_BOLD" "$C_RESET"
  printf '  PID  AT  BT  PRI\n'
  local i
  for ((i=0;i<N;i++)); do
    printf '  %3d  %2d  %2d  %3d\n' "${PID[i]}" "${AT[i]}" "${BT[i]}" "${PRI[i]}"
  done
  printf '\n'
  menu_select "Choose a CPU scheduler" "FCFS" "SJF (non-preemptive)" "Round Robin" "Priority"
  case "$MENU_RESULT" in
    0) CH1_ALGO="fcfs" ;; 1) CH1_ALGO="sjf" ;; 2) CH1_ALGO="round_robin" ;; 3) CH1_ALGO="priority" ;; *) CH1_ALGO="fcfs" ;;
  esac
  case "$CH1_ALGO" in
    fcfs) fcfs_run ;; sjf) sjf_run ;; round_robin) rr_run ;; priority) priority_run ;;
  esac
  clear; draw_chrome; goto 4 1
  printf '%sYour choice: %s%s\n\n' "$C_BOLD" "$CH1_ALGO" "$C_RESET"
  case "$CH1_ALGO" in
    fcfs) fcfs_display ;; sjf) sjf_display ;; round_robin) rr_display ;; priority) priority_display ;;
  esac
  local coh; coh="$(ch1_coherence)"
  printf 'Coherence: %s\n' "$coh"
  wait_enter

  fcfs_run;     local wt_fcfs="$AVG_WT"
  sjf_run;      local wt_sjf="$AVG_WT"
  QUANTUM=2; rr_run; local wt_rr="$AVG_WT"
  priority_run; local wt_pri="$AVG_WT"

  clear; draw_chrome; goto 4 1
  printf '%sComparison (AvgWT):%s\n' "$C_BOLD" "$C_RESET"
  printf '  FCFS: %s\n  SJF: %s\n  RR: %s\n  Priority: %s\n' \
    "$wt_fcfs" "$wt_sjf" "$wt_rr" "$wt_pri"

  local minwt="$wt_fcfs"
  num_lt "$wt_sjf" "$minwt" && minwt="$wt_sjf"
  num_lt "$wt_rr"  "$minwt" && minwt="$wt_rr"
  num_lt "$wt_pri" "$minwt" && minwt="$wt_pri"

  local chosen_wt
  case "$CH1_ALGO" in
    fcfs) chosen_wt="$wt_fcfs" ;; sjf) chosen_wt="$wt_sjf" ;;
    round_robin) chosen_wt="$wt_rr" ;; priority) chosen_wt="$wt_pri" ;;
  esac
  local score=100
  num_le "$chosen_wt" "$minwt" && score=$((score+50))
  (( coh >= 80 )) && score=$((score+30))
  printf '\n%sScore for this chapter: %d%s\n' "$C_GREEN" "$score" "$C_RESET"
  player_add_score "$score"
  player_set_decision ch1_algorithm "$CH1_ALGO"
  player_mark_completed "$CH1_ALGO"
  player_unlock_achievement "first_boot"

  local u1=0 u2=0 u3=0 u4=0
  [[ "$PLAYER_COMPLETED" == *fcfs* ]]        && u1=1
  [[ "$PLAYER_COMPLETED" == *sjf* ]]         && u2=1
  [[ "$PLAYER_COMPLETED" == *round_robin* ]] && u3=1
  [[ "$PLAYER_COMPLETED" == *priority* ]]    && u4=1
  if (( u1 && u2 && u3 && u4 )); then player_unlock_achievement "cpu_master"; fi

  save_game
  chapter_outro 1
  PLAYER_CHAPTER=2; save_game
  router_pop
}
