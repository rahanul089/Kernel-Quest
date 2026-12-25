#!/usr/bin/env bash
# chapter2.sh — contiguous memory allocation.

chapter2_main() {
  chapter_intro 2
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 2: THE MEMORY CRISIS  $C_RESET"
  printf '\n'
  BLOCK_SIZE=(200 300 150 400)
  PROC_SIZE=(); PROC_SIZE[1]=180; PROC_SIZE[2]=250; PROC_SIZE[3]=120; PROC_SIZE[4]=200
  PID=(1 2 3 4)
  printf '%sBlocks:%s 200 300 150 400 KB\n' "$C_BOLD" "$C_RESET"
  printf 'Processes: '
  local p
  for p in 1 2 3 4; do printf 'P%d=%d ' "$p" "${PROC_SIZE[$p]}"; done
  printf '\n\n'
  menu_select "Choose an allocation strategy" "First Fit" "Best Fit" "Worst Fit"
  case "$MENU_RESULT" in
    0) CH2_STRAT="first" ;; 1) CH2_STRAT="best" ;; 2) CH2_STRAT="worst" ;; *) CH2_STRAT="first" ;;
  esac
  case "$CH2_STRAT" in
    first) first_fit_run ;; best) best_fit_run ;; worst) worst_fit_run ;;
  esac
  clear; draw_chrome; goto 4 1
  printf '%sYour strategy: %s%s\n\n' "$C_BOLD" "$CH2_STRAT" "$C_RESET"
  first_fit_display
  wait_enter

  first_fit_run; local f_un=$UNALLOCATED_COUNT f_frag=$INT_FRAG_TOTAL
  best_fit_run;  local b_un=$UNALLOCATED_COUNT b_frag=$INT_FRAG_TOTAL
  worst_fit_run; local w_un=$UNALLOCATED_COUNT w_frag=$INT_FRAG_TOTAL

  clear; draw_chrome; goto 4 1
  printf '%sComparison:%s\n' "$C_BOLD" "$C_RESET"
  printf '  First: unalloc=%s frag=%s\n  Best:  unalloc=%s frag=%s\n  Worst: unalloc=%s frag=%s\n' \
    "$f_un" "$f_frag" "$b_un" "$b_frag" "$w_un" "$w_frag"

  local c_un c_frag
  case "$CH2_STRAT" in
    first) c_un="$f_un"; c_frag="$f_frag" ;;
    best)  c_un="$b_un"; c_frag="$b_frag" ;;
    worst) c_un="$w_un"; c_frag="$w_frag" ;;
  esac
  local score=100
  (( c_un == 0 )) && score=$((score+50))
  local minfrag="$f_frag"
  (( b_frag < minfrag )) && minfrag="$b_frag"
  (( w_frag < minfrag )) && minfrag="$w_frag"
  (( c_frag <= minfrag )) && score=$((score+30))
  local penalty=0
  if (( c_un > 0 && (f_un == 0 || b_un == 0 || w_un == 0) )); then
    penalty=$(( c_un * 20 ))
  fi
  score=$(( score - penalty )); (( score < 0 )) && score=0
  printf '\n%sScore: %d%s\n' "$C_GREEN" "$score" "$C_RESET"
  player_add_score "$score"
  player_set_decision ch2_strategy "$CH2_STRAT"
  player_mark_completed "alloc_${CH2_STRAT}"
  if [[ "$PLAYER_COMPLETED" == *alloc_first* && "$PLAYER_COMPLETED" == *alloc_best* && "$PLAYER_COMPLETED" == *alloc_worst* ]]; then
    player_unlock_achievement "memory_architect"
  fi
  save_game
  chapter_outro 2
  PLAYER_CHAPTER=3; save_game
  router_pop
}
