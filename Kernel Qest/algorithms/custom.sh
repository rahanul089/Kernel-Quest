
#!/
# custom.sh — interactive custom workload input for all algorithm families.

custom_cpu_workload() {
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CUSTOM CPU SCHEDULING WORKLOAD  $C_RESET"
  printf '\n'
  local n
  n="$(read_int_safe "Number of processes (1-10): " "3" 1 10)"
  PID=(); AT=(); BT=(); PRI=(); N="$n"
  local i pid at bt pri
  for ((i=0;i<n;i++)); do
    printf '\n%sProcess %d:%s\n' "$C_CYAN" $((i+1)) "$C_RESET"
    pid="$(read_int_safe "  PID: " "$((i+1))" 1 999)"
    at="$(read_int_safe  "  Arrival Time (0-99): " "0" 0 99)"
    bt="$(read_int_safe  "  Burst Time (1-99): " "1" 1 99)"
    pri="$(read_int_safe "  Priority (1-9, lower=higher): " "1" 1 9)"
    PID[i]="$pid"; AT[i]="$at"; BT[i]="$bt"; PRI[i]="$pri"
  done
  QUANTUM="$(read_int_safe "Time Quantum for Round Robin (1-99): " "2" 1 99)"
  printf '\n'
  menu_select "Pick a scheduler for your custom workload" "FCFS" "SJF" "Round Robin" "Priority"
  case "$MENU_RESULT" in
    0) fcfs_run;     fcfs_display ;;
    1) sjf_run;      sjf_display ;;
    2) rr_run;       rr_display ;;
    3) priority_run; priority_display ;;
    *) return ;;
  esac
  wait_enter
}

custom_memory_workload() {
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CUSTOM MEMORY WORKLOAD  $C_RESET"
  printf '\n'
  local nb i sz np pid psz
  nb="$(read_int_safe "Number of memory blocks (1-10): " "4" 1 10)"
  BLOCK_SIZE=()
  for ((i=0;i<nb;i++)); do
    sz="$(read_int_safe "  Block $((i+1)) size (KB): " "200" 1 9999)"
    BLOCK_SIZE[i]="$sz"
  done
  printf '\n'
  np="$(read_int_safe "Number of processes (1-10): " "4" 1 10)"
  PROC_SIZE=(); PID=()
  for ((i=0;i<np;i++)); do
    pid="$(read_int_safe "  Process $((i+1)) PID: " "$((i+1))" 1 999)"
    psz="$(read_int_safe "  Process $pid size (KB): " "100" 1 9999)"
    PID[i]="$pid"; PROC_SIZE[$pid]="$psz"
  done
  printf '\n'
  menu_select "Pick an allocator for your custom workload" "First Fit" "Best Fit" "Worst Fit" "MFT" "Back"
  case "$MENU_RESULT" in
    0) first_fit_run; first_fit_display ;;
    1) best_fit_run;  best_fit_display ;;
    2) worst_fit_run; worst_fit_display ;;
    3) mft_run;       mft_display ;;
    *) return ;;
  esac
  wait_enter
}

custom_page_workload() {
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CUSTOM PAGE REPLACEMENT WORKLOAD  $C_RESET"
  printf '\n'
  FRAMES="$(read_int_safe "Number of frames (1-10): " "3" 1 10)"
  local raw i tok
  while true; do
    printf '%sReference string (space-separated page numbers, e.g. 1 2 3 1 4): %s' "$C_CYAN" "$C_RESET" >&2
    IFS= read -r raw || raw=""
    [[ -n "$raw" ]] && break
    printf '%s  Cannot be empty.%s\n' "$C_RED" "$C_RESET" >&2
  done
  REFSTR=()
  local bad=0
  for tok in $raw; do
    if is_positive_int "$tok"; then
      REFSTR+=("$tok")
    else
      bad=1; break
    fi
  done
  if (( bad )) || (( ${#REFSTR[@]} == 0 )); then
    dialog "Invalid" "Reference string must be space-separated positive integers."
    return
  fi
  printf '\n'
  menu_select "Pick a pager for your custom reference string" "FIFO" "LRU" "LFU" "OPT" "Back"
  case "$MENU_RESULT" in
    0) fifo_run; fifo_display ;;
    1) lru_run;  lru_display ;;
    2) lfu_run;  lfu_display ;;
    3) opt_run;  opt_display ;;
    *) return ;;
  esac
  wait_enter
}

custom_mvt_demo() {
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CUSTOM MVT SESSION  $C_RESET"
  printf '\n'
  local pool
  pool="$(read_int_safe "Total memory pool size (KB, 100-9999): " "800" 100 9999)"
  mvt_init "$pool"
  ALLOC_BLOCK=()
  while true; do
    clear; draw_chrome; goto 4 1
    printf '%sMVT Regions (pool=%s KB):%s\n\n' "$C_BOLD" "$pool" "$C_RESET"
    mvt_display
    printf '\n'
    menu_select "MVT Action" "Allocate a process" "Release a process" "Done"
    case "$MENU_RESULT" in
      0)
        local pid sz
        pid="$(read_int_safe "  Process PID: " "1" 1 999)"
        sz="$(read_int_safe  "  Size (KB): " "100" 1 "$pool")"
        if mvt_alloc "$pid" "$sz"; then
          printf '%s  Allocated P%s (%s KB).%s\n' "$C_GREEN" "$pid" "$sz" "$C_RESET"
        else
          printf '%s  Allocation failed for P%s (%s KB).%s\n' "$C_RED" "$pid" "$sz" "$C_RESET"
        fi
        sleep 1 ;;
      1)
        local rpid
        rpid="$(read_int_safe "  PID to release: " "1" 1 999)"
        if mvt_release "$rpid"; then
          printf '%s  Released P%s and merged free regions.%s\n' "$C_GREEN" "$rpid" "$C_RESET"
        else
          printf '%s  P%s not found.%s\n' "$C_RED" "$rpid" "$C_RESET"
        fi
        sleep 1 ;;
      *) break ;;
    esac
  done
}

custom_menu() {
  menu_select "Custom Workload — pick a family" \
    "CPU Scheduling (FCFS/SJF/RR/Priority)" \
    "Contiguous Allocation (FF/BF/WF/MFT)" \
    "Page Replacement (FIFO/LRU/LFU/OPT)" \
    "MVT Dynamic Session" \
    "Back"
  case "$MENU_RESULT" in
    0) custom_cpu_workload ;;
    1) custom_memory_workload ;;
    2) custom_page_workload ;;
    3) custom_mvt_demo ;;
    *) : ;;
  esac
}
