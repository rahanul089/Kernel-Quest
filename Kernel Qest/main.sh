#!/usr/bin/env bash
# main.sh — entry point, router, menus, selftests.

set -u

_CLEANED=0
_SAVED_STTY=""
cleanup() {
  [[ $_CLEANED -eq 1 ]] && return 0
  _CLEANED=1
  printf '\033[r' 2>/dev/null || true
  tput cnorm 2>/dev/null || printf '\033[?25h' 2>/dev/null || true
  if [[ -n "$_SAVED_STTY" ]]; then stty "$_SAVED_STTY" 2>/dev/null || true
  else stty echo 2>/dev/null || true; fi
}
term_handler() { exit 130; }
int_handler()  { exit 130; }
if command -v stty >/dev/null 2>&1 && [[ -t 0 ]]; then
  _SAVED_STTY="$(stty -g 2>/dev/null || true)"
fi
trap 'cleanup' EXIT
trap 'term_handler' TERM
trap 'int_handler'  INT

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || { echo "cannot cd to $SCRIPT_DIR"; exit 1; }

source config.sh
source utils.sh
source ui.sh
source player.sh
source save.sh
source story.sh

# ---- algorithms & chapters ------------------------------------------------
source algorithms/fcfs.sh
source algorithms/sjf.sh
source algorithms/priority.sh
source algorithms/round_robin.sh
source algorithms/first_fit.sh
source algorithms/best_fit.sh
source algorithms/worst_fit.sh
source algorithms/mft.sh
source algorithms/mvt.sh
source algorithms/fifo.sh
source algorithms/lru.sh
source algorithms/lfu.sh
source algorithms/custom.sh

source chapters/chapter1.sh
source chapters/chapter2.sh
source chapters/chapter3.sh
source chapters/chapter4.sh
source chapters/chapter5.sh
source chapters/chapter6.sh

# ---- shared Gantt renderer ------------------------------------------------
gantt() {
  local i color label
  printf '%sGantt:%s\n' "$C_BOLD" "$C_RESET"
  for ((i=0;i<${#GANTT_PID[@]};i++)); do
    if [[ "${GANTT_PID[$i]}" == "IDLE" ]]; then color="$C_RED"; label="IDLE"
    else color="$C_CYAN"; label="P${GANTT_PID[$i]}"; fi
    printf '  %s%s%s  [%s -> %s]\n' "$color" "$label" "$C_RESET" "${GANTT_START[$i]}" "${GANTT_END[$i]}"
  done
  printf '  '
  for ((i=0;i<${#GANTT_PID[@]};i++)); do
    local dur=$(( GANTT_END[i] - GANTT_START[i] )); [[ $dur -lt 1 ]] && dur=1
    local ch="█"; [[ "${GANTT_PID[$i]}" == "IDLE" ]] && ch="░"
    local col="$C_CYAN"; [[ "${GANTT_PID[$i]}" == "IDLE" ]] && col="$C_RED"
    printf '%s%s%s' "$col" "$(printf '%*s' "$dur" '' | tr ' ' "$ch")" "$C_RESET"
  done
  printf '\n'
}

source visual.sh

# ---- router ---------------------------------------------------------------
SCREEN_STACK=()
router_push()    { SCREEN_STACK+=("$1"); }
router_pop()     { unset 'SCREEN_STACK[${#SCREEN_STACK[@]}-1]' 2>/dev/null || true
                   SCREEN_STACK=("${SCREEN_STACK[@]}"); }
router_current() { printf '%s' "${SCREEN_STACK[${#SCREEN_STACK[@]}-1]:-}"; }

# ---- ensure data files ----------------------------------------------------
ensure_data_files() {
  mkdir -p "$DATA_DIR"
  [[ -f "$SAVE_FILE" ]] || : > "$SAVE_FILE"
  [[ -f "$DEC_FILE"  ]] || : > "$DEC_FILE"
  if [[ ! -f "$FRAG_FILE" ]]; then
    cat > "$FRAG_FILE" <<'EOF'
a childhood street in Meridian
the taste of synthetic rain
a lost root key
the hum of the old datacenter
a face behind a terminal
the color of the city at dawn
the first line of kernel logs
a song the city used to play
the smell of ozone after a reboot
a promise made at the gate
the last backup that survived
a user who trusted the system
EOF
  fi
  if [[ ! -f "$ACH_FILE" ]]; then
    cat > "$ACH_FILE" <<'EOF'
first_boot|First Boot|Finish Chapter 1
cpu_master|CPU Master|Use all four schedulers
memory_architect|Memory Architect|Use all three allocators
partition_expert|Partition Expert|Use both MFT and MVT
page_guardian|Page Guardian|Use FIFO, LRU and LFU
zero_fault|Zero Fault|Reach the OPT minimum fault count
archivist|The Archivist|Choose LFU
triage_master|Triage Master|Complete Chapter 5 on Hard
unauthorized_process|The Unauthorized Process|Survive boss round 1
system_savior|System Savior|Achieve Perfect Restoration
scars_remain|Scars Remain|Achieve Partial Restoration
learning_not_punished|Learning Is Not Punished|Retry after System Failure
EOF
  fi
}

# ---- chapter routing ------------------------------------------------------
dispatch_chapter() {
  local ch="$1"
  case "$ch" in
    1) chapter1_main ;;
    2) chapter2_main ;;
    3) chapter3_main ;;
    4) chapter4_main ;;
    5) chapter5_main ;;
    6) chapter6_main ;;
    *) router_pop ;;
  esac
}

# ---- screens --------------------------------------------------------------
screen_main_menu() {
  menu_select "KERNEL QUEST: THE LAST SYSTEM" \
    "New Game" "Continue" "Instructions" "Achievements" "Practice Mode" "Challenge Mode" "Exit"
  case "$MENU_RESULT" in
    0) new_game ;;
    1) continue_game ;;
    2) router_push instructions ;;
    3) router_push achievements ;;
    4) router_push practice ;;
    5) router_push challenge ;;
    6) clear; reset_scroll_region; show_cursor; exit 0 ;;
  esac
}

new_game() {
  clear; draw_chrome; goto 4 1
  local name
  while true; do
    printf '%sEnter your name (1-24 chars, letters/numbers/spaces): %s' "$C_CYAN" "$C_RESET"
    IFS= read -r name || exit 0
    if save_validate_name "$name"; then break; fi
    printf '%s  Invalid name.%s\n' "$C_RED" "$C_RESET"
  done
  player_init
  PLAYER_NAME="$name"
  prologue
  PLAYER_CHAPTER=1
  save_game
  router_push chapter
}

continue_game() {
  if ! save_exists; then dialog "No save" "No savegame found. Start a New Game."; return; fi
  load_game
  prologue
  router_push chapter
}

screen_instructions() {
  clear; draw_chrome; goto 4 1
  card "Instructions" \
    "Each chapter teaches an OS algorithm." \
    "Choose algorithms; real computation scores you." \
    "Invalid input costs $INVALID_HP_COST HP (max $INVALID_HP_MAX per chapter)." \
    "Save is automatic after chapters and decisions." \
    "Practice mode: any algorithm, no HP loss." \
    "Challenge mode: random scenarios with multipliers."
  wait_enter
}

screen_achievements() {
  clear; draw_chrome; goto 4 1
  card "Achievements" \
    "Unlocked: ${PLAYER_ACHIEVEMENTS:-none}" \
    "Completed: ${PLAYER_COMPLETED:-none}" \
    "Score: $PLAYER_SCORE  HP: $PLAYER_HP  Energy: $PLAYER_ENERGY"
  wait_enter
}

screen_practice() {
  clear; draw_chrome; goto 4 1
  printf '%sPractice Mode%s — any of the 12 algorithms, no HP loss.\n\n' "$C_BOLD" "$C_RESET"
  menu_select "Pick an algorithm" \
    "Custom Workload..." \
    "FCFS" "SJF" "Round Robin" "Priority" \
    "First Fit" "Best Fit" "Worst Fit" \
    "MFT" "MVT" "FIFO" "LRU" "LFU" "Back"
  case "$MENU_RESULT" in
    0) custom_menu ;;
    1|2|3|4)
      PID=(1 2 3); AT=(0 1 2); BT=(4 2 5); PRI=(2 1 3); N=3; QUANTUM=2
      case "$MENU_RESULT" in
        1) fcfs_run;     fcfs_display ;;
        2) sjf_run;      sjf_display ;;
        3) rr_run;       rr_display ;;
        4) priority_run; priority_display ;;
      esac
      wait_enter ;;
    5|6|7)
      BLOCK_SIZE=(200 300 150); PROC_SIZE=(); PROC_SIZE[1]=180; PROC_SIZE[2]=250; PROC_SIZE[3]=120; PID=(1 2 3)
      case "$MENU_RESULT" in
        5) first_fit_run; first_fit_display ;;
        6) best_fit_run;  best_fit_display ;;
        7) worst_fit_run; worst_fit_display ;;
      esac
      wait_enter ;;
    8)
      BLOCK_SIZE=(200 200 200 200); PROC_SIZE=(); PROC_SIZE[1]=150; PROC_SIZE[2]=200; PROC_SIZE[3]=100; PROC_SIZE[4]=250; PID=(1 2 3 4)
      mft_run; mft_display; wait_enter ;;
    9)
      mvt_init 800; ALLOC_BLOCK=()
      mvt_alloc 1 150; mvt_alloc 2 200; mvt_alloc 3 100; mvt_alloc 4 250
      mvt_display; wait_enter ;;
    10|11|12)
      FRAMES=3; REFSTR=(1 2 3 1 4 2 5)
      case "$MENU_RESULT" in
        10) fifo_run; fifo_display ;;
        11) lru_run;  lru_display ;;
        12) lfu_run;  lfu_display ;;
      esac
      wait_enter ;;
    *) : ;;
  esac
  router_pop
}

screen_challenge() {
  menu_select "Challenge Mode" "Easy (x1.0)" "Medium (x1.5)" "Hard (x2.0)" "Back"
  case "$MENU_RESULT" in
    0) run_challenge "easy" ;;
    1) run_challenge "medium" ;;
    2) run_challenge "hard" ;;
    *) : ;;
  esac
  router_pop
}

run_challenge() {
  local tier="$1"
  ch5_generate_scenario "$tier"
  clear; draw_chrome; goto 4 1
  printf '%sChallenge (%s, x%s)%s\n' "$C_BOLD" "$tier" "$CH5_MULT" "$C_RESET"
  printf '  Processes: %s  Blocks: %s  Frames: %s  Refs: %s\n' \
    "$N" "${#BLOCK_SIZE[@]}" "$FRAMES" "${#REFSTR[@]}"
  wait_enter
  menu_select "Pick a scheduler" "FCFS" "SJF" "Round Robin" "Priority"
  case "$MENU_RESULT" in 0) local s="fcfs";; 1) local s="sjf";; 2) local s="round_robin";; 3) local s="priority";; *) local s="fcfs";; esac
  menu_select "Pick an allocator" "First Fit" "Best Fit" "Worst Fit"
  case "$MENU_RESULT" in 0) local a="first_fit";; 1) local a="best_fit";; 2) local a="worst_fit";; *) local a="first_fit";; esac
  menu_select "Pick a pager" "FIFO" "LRU" "LFU"
  case "$MENU_RESULT" in 0) local p="fifo";; 1) local p="lru";; 2) local p="lfu";; *) local p="fifo";; esac
  ch5_run_selected "$s" "$a" "$p"
  printf 'Sample run — AvgWT: %s  Unalloc: %s  Faults: %s\n' \
    "$CH5_R_WT" "$CH5_R_UN" "$CH5_R_FAULTS"
  wait_enter
}

# ---- render loop ----------------------------------------------------------
render() { clear; draw_chrome; }

run_app() {
  script_init
  trap 'term_size; render' WINCH
  while true; do
    local scr; scr="$(router_current)"
    case "$scr" in
      main_menu)     screen_main_menu ;;
      instructions)  screen_instructions; router_pop ;;
      achievements)  screen_achievements; router_pop ;;
      practice)      screen_practice ;;
      challenge)     screen_challenge ;;
      chapter)       dispatch_chapter "$PLAYER_CHAPTER" ;;
      "")            router_push main_menu ;;
      *)             router_pop ;;
    esac
  done
}

# ---- selftests ------------------------------------------------------------
run_selftests() {
  local fail=0
  echo "== utils =="
  is_int "42"       || { echo "FAIL is_int 42"; fail=1; }
  is_int "-3"       || { echo "FAIL is_int -3"; fail=1; }
  is_int "abc"      && { echo "FAIL is_int abc"; fail=1; }
  is_positive_int 0 && { echo "FAIL pos 0"; fail=1; }
  is_positive_int 1 || { echo "FAIL pos 1"; fail=1; }

  echo "== numeric comparisons =="
  num_lt "9.00" "10.00" || { echo "FAIL num_lt 9<10"; fail=1; }
  num_lt "10.00" "9.00" && { echo "FAIL num_lt 10<9"; fail=1; }
  num_le "5.00" "5.00"  || { echo "FAIL num_le eq"; fail=1; }
  num_gt "2.5"  "1.5"   || { echo "FAIL num_gt"; fail=1; }
  num_eq "1.0"  "1"     || { echo "FAIL num_eq 1.0==1"; fail=1; }

  echo "== averages =="
  [[ "$(safe_avg 10 4)" == "2.50" ]] || { echo "FAIL avg"; fail=1; }
  [[ "$(safe_avg 1 0)"  == "0.00" ]] || { echo "FAIL avg div0"; fail=1; }
  [[ "$(safe_ratio 3 4)" == "0.75" ]] || { echo "FAIL ratio"; fail=1; }
  [[ "$(safe_ratio 1 0)" == "0.00" ]] || { echo "FAIL ratio div0"; fail=1; }

  echo "== clamp_str / strip_ansi =="
  [[ "$(clamp_str "hello world" 5)" == "hell…" ]] || { echo "FAIL clamp"; fail=1; }
  [[ "$(clamp_str "hi" 5)"          == "hi"    ]] || { echo "FAIL clamp short"; fail=1; }
  local raw=$'\033[31mred\033[0m'
  [[ "$(strip_ansi "$raw")" == "red" ]] || { echo "FAIL strip_ansi"; fail=1; }

  echo "== save round-trip (temp dir) =="
  local old_data="$DATA_DIR" old_save="$SAVE_FILE" old_dec="$DEC_FILE"
  DATA_DIR="$(mktemp -d)"; SAVE_FILE="$DATA_DIR/savegame.txt"; DEC_FILE="$DATA_DIR/decisions.txt"
  player_init
  PLAYER_NAME="TestUser"; PLAYER_HP=77; PLAYER_ENERGY=33; PLAYER_SCORE=123
  PLAYER_CHAPTER=2; PLAYER_COMPLETED="fcfs"; PLAYER_ACHIEVEMENTS="first_boot"
  PLAYER_FRAGMENTS_PRESERVED=2; PLAYER_FRAGMENTS_LOST=1; PLAYER_LOST_FRAG_INDICES="0"
  DECISIONS["ch1_algorithm"]="sjf"; DECISIONS["ch3_choice"]="mvt"
  save_game
  player_init
  load_game
  [[ "$PLAYER_NAME" == "TestUser" ]] || { echo "FAIL save name"; fail=1; }
  [[ "$PLAYER_HP" == "77"         ]] || { echo "FAIL save hp"; fail=1; }
  [[ "$PLAYER_SCORE" == "123"     ]] || { echo "FAIL save score"; fail=1; }
  [[ "$PLAYER_CHAPTER" == "2"     ]] || { echo "FAIL save ch"; fail=1; }
  [[ "${DECISIONS[ch1_algorithm]}" == "sjf" ]] || { echo "FAIL save dec1"; fail=1; }
  [[ "${DECISIONS[ch3_choice]}"    == "mvt" ]] || { echo "FAIL save dec3"; fail=1; }
  rm -rf "$DATA_DIR"
  DATA_DIR="$old_data"; SAVE_FILE="$old_save"; DEC_FILE="$old_dec"

  echo "== fcfs =="
  PID=(1 2); AT=(0 0); BT=(5 3); N=2; fcfs_run
  [[ "${WT[0]}" == "0" && "${WT[1]}" == "5" ]] || { echo "FAIL fcfs simul"; fail=1; }
  PID=(1 2); AT=(0 10); BT=(2 3); N=2; fcfs_run
  [[ "$IDLE_TIME" == "8" ]] || { echo "FAIL fcfs idle"; fail=1; }

  echo "== sjf =="
  PID=(1 2 3); AT=(0 1 2); BT=(8 4 9); N=3; sjf_run
  [[ "${CT[0]}" == "8" && "${CT[1]}" == "12" && "${CT[2]}" == "21" ]] || { echo "FAIL sjf"; fail=1; }

  echo "== priority =="
  PID=(1 2 3); AT=(0 0 0); BT=(5 3 2); PRI=(3 1 2); N=3; priority_run
  [[ "${CT[1]}" == "3" && "${CT[2]}" == "5" && "${CT[0]}" == "10" ]] || { echo "FAIL priority"; fail=1; }

  echo "== round_robin =="
  PID=(1 2 3); AT=(0 0 0); BT=(5 3 2); QUANTUM=2; N=3; rr_run
  [[ "${CT[2]}" == "6" && "${CT[1]}" == "9" && "${CT[0]}" == "10" ]] || { echo "FAIL rr q2"; fail=1; }
  QUANTUM=10; AT=(0 0); BT=(2 3); PID=(1 2); N=2; rr_run
  [[ "${CT[0]}" == "2" && "${CT[1]}" == "5" ]] || { echo "FAIL rr q>max"; fail=1; }
  QUANTUM=0; if rr_run 2>/dev/null; then echo "FAIL rr q0"; fail=1; fi

  echo "== first_fit =="
  BLOCK_SIZE=(100 200); PROC_SIZE=(); PROC_SIZE[1]=100; PID=(1); first_fit_run
  [[ "${ALLOC_BLOCK[1]}" == "0" && "${LEFTOVER[1]}" == "0" ]] || { echo "FAIL ff exact"; fail=1; }
  BLOCK_SIZE=(50 60); PROC_SIZE=(); PROC_SIZE[1]=100; PID=(1); first_fit_run
  [[ "${ALLOC_BLOCK[1]}" == "-1" && "$UNALLOCATED_COUNT" == "1" ]] || { echo "FAIL ff oversize"; fail=1; }
  BLOCK_SIZE=(500); PROC_SIZE=(); PROC_SIZE[1]=100; PROC_SIZE[2]=200; PID=(1 2); first_fit_run
  [[ "${ALLOC_BLOCK[1]}" == "0" && "${ALLOC_BLOCK[2]}" == "-1" ]] || { echo "FAIL ff compete"; fail=1; }

  echo "== best_fit =="
  BLOCK_SIZE=(100 200 300); PROC_SIZE=(); PROC_SIZE[1]=150; PID=(1); best_fit_run
  [[ "${ALLOC_BLOCK[1]}" == "1" && "${LEFTOVER[1]}" == "50" ]] || { echo "FAIL bf"; fail=1; }

  echo "== worst_fit =="
  BLOCK_SIZE=(100 200 300); PROC_SIZE=(); PROC_SIZE[1]=150; PID=(1); worst_fit_run
  [[ "${ALLOC_BLOCK[1]}" == "2" && "${LEFTOVER[1]}" == "150" ]] || { echo "FAIL wf"; fail=1; }

  echo "== mft =="
  BLOCK_SIZE=(100 100); PROC_SIZE=(); PROC_SIZE[1]=150; PID=(1); mft_run
  [[ "${ALLOC_BLOCK[1]}" == "-1" ]] || { echo "FAIL mft oversize"; fail=1; }
  BLOCK_SIZE=(100); PROC_SIZE=(); PROC_SIZE[1]=100; PID=(1); mft_run
  [[ "${LEFTOVER[1]}" == "0" ]] || { echo "FAIL mft exact"; fail=1; }

  echo "== mvt (double-merge regression) =="
  mvt_init 1000; mvt_alloc 1 300; mvt_alloc 2 200; mvt_alloc 3 500
  # regions: [P1 300][P2 200][P3 500]
  mvt_release 1; mvt_release 3
  # regions: [FREE 300][P2 200][FREE 500]
  mvt_release 2
  # must merge both sides -> one FREE 1000
  [[ "$(mvt_free_region_count)" == "1" ]] || { echo "FAIL mvt double-merge count"; fail=1; }
  [[ "$(mvt_free_total)"        == "1000" ]] || { echo "FAIL mvt double-merge total"; fail=1; }
  mvt_init 1000; mvt_alloc 1 300; mvt_alloc 2 200; mvt_release 1; mvt_release 2
  [[ "$(mvt_free_region_count)" == "1" && "$(mvt_free_total)" == "1000" ]] || { echo "FAIL mvt simple"; fail=1; }

  echo "== fifo =="
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5); fifo_run
  [[ "$FAULTS" == "5" && "$HITS" == "2" ]] || { echo "FAIL fifo hv ($FAULTS/$HITS)"; fail=1; }

  echo "== lru =="
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5); lru_run
  [[ "$FAULTS" == "6" && "$HITS" == "1" ]] || { echo "FAIL lru hv ($FAULTS/$HITS)"; fail=1; }

  echo "== lfu =="
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5); lfu_run
  [[ "$FAULTS" == "6" && "$HITS" == "1" ]] || { echo "FAIL lfu hv ($FAULTS/$HITS)"; fail=1; }

  echo "== opt =="
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5); opt_run
  [[ "$FAULTS" == "5" ]] || { echo "FAIL opt hv ($FAULTS)"; fail=1; }

  echo "----"
  if (( fail == 0 )); then echo "ALL TESTS PASS"; else echo "SOME TESTS FAILED"; fi
  return $fail
}

main() {
  ensure_data_files
  if [[ "${1:-}" == "--selftest" ]]; then
    run_selftests; exit $?
  fi
  term_size
  load_game
  router_push main_menu
  run_app
}

main "$@"
