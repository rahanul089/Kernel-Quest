#!/usr/bin/env bash
# chapter5.sh — combined OS challenge.

ch5_generate_scenario() {
  local tier="$1"
  local np nb nf nr mult
  case "$tier" in
    easy)   np=3; nb=3; nf=2; nr=6;  mult="$TIER_EASY_MULT" ;;
    medium) np=5; nb=4; nf=3; nr=10; mult="$TIER_MEDIUM_MULT" ;;
    hard)   np=7; nb=5; nf=3; nr=15; mult="$TIER_HARD_MULT" ;;
    *)      np=3; nb=3; nf=2; nr=6;  mult=1.0 ;;
  esac
  local i
  PID=(); AT=(); BT=(); PRI=(); N="$np"
  for ((i=0;i<np;i++)); do
    PID[i]=$((i+1)); AT[i]=$(( RANDOM % 5 )); BT[i]=$(( 1 + RANDOM % 8 )); PRI[i]=$(( 1 + RANDOM % 5 ))
  done
  BLOCK_SIZE=(); for ((i=0;i<nb;i++)); do BLOCK_SIZE[i]=$(( 100 + RANDOM % 300 )); done
  PROC_SIZE=(); for ((i=0;i<np;i++)); do PROC_SIZE[$((i+1))]=$(( 50 + RANDOM % 250 )); done
  FRAMES="$nf"; REFSTR=(); for ((i=0;i<nr;i++)); do REFSTR[i]=$(( 1 + RANDOM % 5 )); done
  CH5_MULT="$mult"; CH5_TIER="$tier"
}

ch5_run_selected() {
  local s="$1" a="$2" p="$3"
  QUANTUM=2
  case "$s" in fcfs) fcfs_run;; sjf) sjf_run;; round_robin) rr_run;; priority) priority_run;; esac
  local wt="$AVG_WT"
  case "$a" in first_fit) first_fit_run;; best_fit) best_fit_run;; worst_fit) worst_fit_run;; esac
  local un="$UNALLOCATED_COUNT" frag="$INT_FRAG_TOTAL"
  case "$p" in fifo) fifo_run;; lru) lru_run;; lfu) lfu_run;; esac
  CH5_R_WT="$wt"; CH5_R_UN="$un"; CH5_R_FRAG="$frag"; CH5_R_FAULTS="$FAULTS"
}

ch5_best_combo() {
  local -a oPID=("${PID[@]}") oAT=("${AT[@]}") oBT=("${BT[@]}") oPRI=("${PRI[@]}")
  local oN="$N" oQ="${QUANTUM:-2}"
  local -a oBS=("${BLOCK_SIZE[@]}") oRef=("${REFSTR[@]}") oFrames="$FRAMES"
  local -A oPS=(); local k
  for k in "${!PROC_SIZE[@]}"; do oPS[$k]="${PROC_SIZE[$k]}"; done

  local best_sch="" best_alloc="" best_pager="" best_wt="" best_un="" best_faults=""
  local s a p
  for s in fcfs sjf round_robin priority; do
    for a in first_fit best_fit worst_fit; do
      for p in fifo lru lfu; do
        PID=("${oPID[@]}"); AT=("${oAT[@]}"); BT=("${oBT[@]}"); PRI=("${oPRI[@]}"); N="$oN"
        BLOCK_SIZE=("${oBS[@]}"); PROC_SIZE=(); for k in "${!oPS[@]}"; do PROC_SIZE[$k]="${oPS[$k]}"; done
        FRAMES="$oFrames"; REFSTR=("${oRef[@]}"); QUANTUM=2
        case "$s" in fcfs) fcfs_run;; sjf) sjf_run;; round_robin) rr_run;; priority) priority_run;; esac
        local wt="$AVG_WT"
        case "$a" in first_fit) first_fit_run;; best_fit) best_fit_run;; worst_fit) worst_fit_run;; esac
        local un="$UNALLOCATED_COUNT"
        case "$p" in fifo) fifo_run;; lru) lru_run;; lfu) lfu_run;; esac
        local fl="$FAULTS"
        if [[ -z "$best_sch" ]]; then
          best_sch="$s"; best_alloc="$a"; best_pager="$p"; best_wt="$wt"; best_un="$un"; best_faults="$fl"
        else
          local better=0
          num_lt "$wt" "$best_wt" && better=1
          if (( better == 0 )) && num_eq "$wt" "$best_wt"; then
            if (( un < best_un )); then better=1
            elif (( un == best_un )) && (( fl < best_faults )); then better=1
            fi
          fi
          if (( better == 1 )); then
            best_sch="$s"; best_alloc="$a"; best_pager="$p"; best_wt="$wt"; best_un="$un"; best_faults="$fl"
          fi
        fi
      done
    done
  done

  CH5_BEST_SCH="$best_sch"; CH5_BEST_ALLOC="$best_alloc"; CH5_BEST_PAGER="$best_pager"
  CH5_BEST_WT="$best_wt"; CH5_BEST_UN="$best_un"; CH5_BEST_FAULTS="$best_faults"

  PID=("${oPID[@]}"); AT=("${oAT[@]}"); BT=("${oBT[@]}"); PRI=("${oPRI[@]}"); N="$oN"
  BLOCK_SIZE=("${oBS[@]}"); PROC_SIZE=(); for k in "${!oPS[@]}"; do PROC_SIZE[$k]="${oPS[$k]}"; done
  FRAMES="$oFrames"; REFSTR=("${oRef[@]}"); QUANTUM="$oQ"
}

chapter5_main() {
  chapter_intro 5
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 5: SYSTEM OVERLOAD  $C_RESET"
  printf '\n'
  menu_select "Choose difficulty" "Easy (x1.0)" "Medium (x1.5)" "Hard (x2.0)"
  case "$MENU_RESULT" in
    0) CH5_TIER="easy" ;; 1) CH5_TIER="medium" ;; 2) CH5_TIER="hard" ;; *) CH5_TIER="easy" ;;
  esac
  ch5_generate_scenario "$CH5_TIER"
  clear; draw_chrome; goto 4 1
  printf '%sScenario (%s, x%s):%s\n' "$C_BOLD" "$CH5_TIER" "$CH5_MULT" "$C_RESET"
  printf '  Processes: %s  Blocks: %s  Frames: %s  Refs: %s\n' \
    "$N" "${#BLOCK_SIZE[@]}" "$FRAMES" "${#REFSTR[@]}"
  wait_enter
  menu_select "Pick a scheduler" "FCFS" "SJF" "Round Robin" "Priority"
  case "$MENU_RESULT" in 0) CH5_S="fcfs";; 1) CH5_S="sjf";; 2) CH5_S="round_robin";; 3) CH5_S="priority";; *) CH5_S="fcfs";; esac
  menu_select "Pick an allocator" "First Fit" "Best Fit" "Worst Fit"
  case "$MENU_RESULT" in 0) CH5_A="first_fit";; 1) CH5_A="best_fit";; 2) CH5_A="worst_fit";; *) CH5_A="first_fit";; esac
  menu_select "Pick a pager" "FIFO" "LRU" "LFU"
  case "$MENU_RESULT" in 0) CH5_P="fifo";; 1) CH5_P="lru";; 2) CH5_P="lfu";; *) CH5_P="fifo";; esac

  ch5_run_selected "$CH5_S" "$CH5_A" "$CH5_P"
  clear; draw_chrome; goto 4 1
  printf '%sYour combo: %s / %s / %s%s\n' "$C_BOLD" "$CH5_S" "$CH5_A" "$CH5_P" "$C_RESET"
  printf '  AvgWT: %s  Unallocated: %s  InternalFrag: %s  Faults: %s\n\n' \
    "$CH5_R_WT" "$CH5_R_UN" "$CH5_R_FRAG" "$CH5_R_FAULTS"
  wait_enter

  ch5_best_combo
  clear; draw_chrome; goto 4 1
  printf '%sBest combo: %s / %s / %s%s\n' "$C_BOLD" "$CH5_BEST_SCH" "$CH5_BEST_ALLOC" "$CH5_BEST_PAGER" "$C_RESET"
  printf '  Best AvgWT: %s  Best Unalloc: %s  Best Faults: %s\n\n' \
    "$CH5_BEST_WT" "$CH5_BEST_UN" "$CH5_BEST_FAULTS"
  local base=100; local mult="$CH5_MULT"; local total
  total="$(awk -v b="$base" -v m="$mult" 'BEGIN{printf "%d", b*m}')"
  local is_best=0
  if [[ "$CH5_S" == "$CH5_BEST_SCH" && "$CH5_A" == "$CH5_BEST_ALLOC" && "$CH5_P" == "$CH5_BEST_PAGER" ]]; then
    is_best=1
  fi
  if (( is_best )); then
    total=$(( total + $(awk -v m="$mult" 'BEGIN{printf "%d", 100*m}') ))
  fi
  printf '%sChapter score: %d%s\n' "$C_GREEN" "$total" "$C_RESET"
  player_add_score "$total"
  if [[ "$CH5_TIER" == "hard" ]]; then player_unlock_achievement "triage_master"; fi
  save_game
  chapter_outro 5
  PLAYER_CHAPTER=6; save_game
  router_pop
}
