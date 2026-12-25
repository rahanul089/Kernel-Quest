#!/usr/bin/env bash
# chapter6.sh — final boss.

boss_rank() {
  local chosen="$1"; shift
  local -a vals=("$@")
  local sorted_str; sorted_str="$(printf '%s\n' "${vals[@]}" | sort -g | tr '\n' ' ')"
  local rank=0 v
  for v in $sorted_str; do
    if num_le "$chosen" "$v"; then echo "$rank"; return; fi
    rank=$((rank+1))
  done
  echo "$(( ${#vals[@]} - 1 ))"
}

boss_mutate_r1() {
  local ni=$N
  PID[$ni]=$(( 100 + RANDOM % 50 )); AT[$ni]=0; BT[$ni]=2; PRI[$ni]=0; N=$((N+1))
}
boss_mutate_r2_safe() {
  local i best=-1
  for ((i=0;i<${#BLOCK_SIZE[@]};i++)); do
    if (( best == -1 || BLOCK_SIZE[i] > BLOCK_SIZE[best] )); then best=$i; fi
  done
  if (( best >= 0 && BLOCK_SIZE[best] > 1 )); then
    local orig="${BLOCK_SIZE[best]}"; local half=$(( orig / 2 ))
    BLOCK_SIZE[best]="$half"; BLOCK_SIZE+=("$(( orig - half ))")
  fi
}
boss_mutate_r3() {
  local -a newref=(); local i
  for ((i=0;i<${#REFSTR[@]};i++)); do
    newref+=("${REFSTR[i]}")
    if (( i >= 2 )); then newref+=("${REFSTR[i-2]}"); fi
  done
  REFSTR=("${newref[@]}")
}

chapter6_main() {
  chapter_intro 6
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 6: THE LAST EXECUTION  $C_RESET"
  printf '\n'
  PID=(1 2 3 4); AT=(0 1 2 3); BT=(5 3 8 2); PRI=(2 1 4 3); N=4; QUANTUM=2
  BLOCK_SIZE=(200 300 150 400)
  PROC_SIZE=(); PROC_SIZE[1]=180; PROC_SIZE[2]=250; PROC_SIZE[3]=120; PROC_SIZE[4]=200
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5)

  menu_select "Initial scheduler" "FCFS" "SJF" "Round Robin" "Priority"
  case "$MENU_RESULT" in 0) BOSS_S="fcfs";; 1) BOSS_S="sjf";; 2) BOSS_S="round_robin";; 3) BOSS_S="priority";; *) BOSS_S="fcfs";; esac
  menu_select "Initial allocator" "First Fit" "Best Fit" "Worst Fit"
  case "$MENU_RESULT" in 0) BOSS_A="first_fit";; 1) BOSS_A="best_fit";; 2) BOSS_A="worst_fit";; *) BOSS_A="first_fit";; esac
  menu_select "Initial pager" "FIFO" "LRU" "LFU"
  case "$MENU_RESULT" in 0) BOSS_P="fifo";; 1) BOSS_P="lru";; 2) BOSS_P="lfu";; *) BOSS_P="fifo";; esac

  local round rounds_survived=0 optimal_rounds=0 failed=0
  for ((round=1; round<=BOSS_ROUNDS; round++)); do
    clear; draw_chrome; goto 4 1
    printf '%s=== BOSS ROUND %d ===%s\n\n' "$C_BOLD" "$round" "$C_RESET"
    case "$round" in
      1) boss_mutate_r1; printf 'NEXUS injects a fake high-priority process.\n' ;;
      2) boss_mutate_r2_safe; printf 'NEXUS splits the largest free block in two.\n' ;;
      3) boss_mutate_r3; printf 'NEXUS rewrites the reference string to re-reference evicted pages.\n' ;;
      4) boss_mutate_r1; boss_mutate_r2_safe; boss_mutate_r3; printf 'NEXUS applies ALL THREE mutations.\n' ;;
    esac
    if [[ "$round" == "1" || "$round" == "4" ]]; then
      menu_select "Re-select scheduler" "FCFS" "SJF" "Round Robin" "Priority"
      case "$MENU_RESULT" in 0) BOSS_S="fcfs";; 1) BOSS_S="sjf";; 2) BOSS_S="round_robin";; 3) BOSS_S="priority";; *) : ;; esac
    fi
    if [[ "$round" == "2" || "$round" == "4" ]]; then
      menu_select "Re-select allocator" "First Fit" "Best Fit" "Worst Fit"
      case "$MENU_RESULT" in 0) BOSS_A="first_fit";; 1) BOSS_A="best_fit";; 2) BOSS_A="worst_fit";; *) : ;; esac
    fi
    if [[ "$round" == "3" || "$round" == "4" ]]; then
      menu_select "Re-select pager" "FIFO" "LRU" "LFU"
      case "$MENU_RESULT" in 0) BOSS_P="fifo";; 1) BOSS_P="lru";; 2) BOSS_P="lfu";; *) : ;; esac
    fi

    local sch_rank alloc_rank pager_rank total_hp_loss=0
    local -a wt_all=()
    QUANTUM=2
    fcfs_run;     wt_all+=("$AVG_WT")
    sjf_run;      wt_all+=("$AVG_WT")
    rr_run;       wt_all+=("$AVG_WT")
    priority_run; wt_all+=("$AVG_WT")
    local chosen_wt
    case "$BOSS_S" in
      fcfs) fcfs_run; chosen_wt="$AVG_WT" ;;
      sjf) sjf_run; chosen_wt="$AVG_WT" ;;
      round_robin) QUANTUM=2; rr_run; chosen_wt="$AVG_WT" ;;
      priority) priority_run; chosen_wt="$AVG_WT" ;;
    esac
    sch_rank="$(boss_rank "$chosen_wt" "${wt_all[@]}")"

    local -a un_all=()
    first_fit_run; un_all+=("$UNALLOCATED_COUNT")
    best_fit_run;  un_all+=("$UNALLOCATED_COUNT")
    worst_fit_run; un_all+=("$UNALLOCATED_COUNT")
    local chosen_un
    case "$BOSS_A" in
      first_fit) first_fit_run; chosen_un="$UNALLOCATED_COUNT" ;;
      best_fit)  best_fit_run;  chosen_un="$UNALLOCATED_COUNT" ;;
      worst_fit) worst_fit_run; chosen_un="$UNALLOCATED_COUNT" ;;
    esac
    alloc_rank="$(boss_rank "$chosen_un" "${un_all[@]}")"

    local -a fl_all=()
    fifo_run; fl_all+=("$FAULTS")
    lru_run;  fl_all+=("$FAULTS")
    lfu_run;  fl_all+=("$FAULTS")
    local chosen_fl
    case "$BOSS_P" in
      fifo) fifo_run; chosen_fl="$FAULTS" ;;
      lru)  lru_run;  chosen_fl="$FAULTS" ;;
      lfu)  lfu_run;  chosen_fl="$FAULTS" ;;
    esac
    pager_rank="$(boss_rank "$chosen_fl" "${fl_all[@]}")"

    total_hp_loss=$(( sch_rank * BOSS_RANK_HP_COST + alloc_rank * BOSS_RANK_HP_COST + pager_rank * BOSS_RANK_HP_COST ))
    player_damage "$total_hp_loss"
    printf 'Ranks — Scheduler: %s  Allocator: %s  Pager: %s\n' "$sch_rank" "$alloc_rank" "$pager_rank"
    printf 'HP loss this round: %s   HP now: %s\n' "$total_hp_loss" "$PLAYER_HP"
    wait_enter
    if (( PLAYER_HP <= 0 )); then failed=1; break; fi
    rounds_survived=$((rounds_survived+1))
    if (( sch_rank == 0 && alloc_rank == 0 && pager_rank == 0 )); then optimal_rounds=$((optimal_rounds+1)); fi
    [[ "$round" == "1" ]] && player_unlock_achievement "unauthorized_process"
    save_game
  done

  local ending_id
  if (( failed == 1 )); then
    ending_id="SYSTEM_FAILURE"; player_unlock_achievement "learning_not_punished"
  else
    local total=$(( 200 + 50 * rounds_survived + 30 * optimal_rounds ))
    player_add_score "$total"
    if (( rounds_survived == BOSS_ROUNDS && optimal_rounds == BOSS_ROUNDS && PLAYER_HP > 50 && PLAYER_SCORE >= PERFECT_SCORE )); then
      ending_id="PERFECT_RESTORATION"; player_unlock_achievement "system_savior"
    else
      ending_id="PARTIAL_RESTORATION"; player_unlock_achievement "scars_remain"
    fi
  fi
  save_game
  ending "$ending_id"
  save_game
  router_pop
}
