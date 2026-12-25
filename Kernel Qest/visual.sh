#!/usr/bin/env bash
# visual.sh - game layer: pictures, hints, consequences, stars, HTML report.

# Keep a copy of an original function under a new name, so we can extend it.
keep() { eval "$(declare -f "$1" | sed "1s/^$1/$2/")"; }
keep chapter_outro outro_orig
keep ending ending_orig
keep boss_mutate_r2_safe split_orig

block() { # block COLOR_CODE TEXT
  if [[ -n $C_RESET ]]; then printf '\033[%sm %s \033[0m' "$1" "$2"; else printf '[%s]' "$2"; fi
}
SLOW=${SLOW:-0}
tick() { [[ -t 1 && ${FAST:-0} != 1 ]] && sleep "$1"; return 0; }
step() { # slow motion: explain and wait; otherwise short pause
  if [[ $SLOW == 1 ]]; then printf '     %s' "$2"; read_key; echo; else tick "$1"; fi
}

# ---- pictures --------------------------------------------------------------
gantt() {
  local i t
  printf '%sCPU timeline%s\n' "$C_BOLD" "$C_RESET"
  for ((i=0;i<${#GANTT_PID[@]};i++)); do
    printf '  %3s-%-3s %-5s ' "${GANTT_START[i]}" "${GANTT_END[i]}" "${GANTT_PID[i]}"
    for ((t=GANTT_START[i]; t<GANTT_END[i]; t++)); do
      if [[ ${GANTT_PID[i]} == IDLE ]]; then printf '.'; else block "4$(( GANTT_PID[i] % 6 + 1 ));97" ""; fi
      tick 0.08
    done
    echo
    step 0 "${GANTT_PID[i]} held the CPU from ${GANTT_START[i]} to ${GANTT_END[i]}. (Enter)"
  done
}
memory_map() {
  local b i p free
  printf '%sMemory shelves%s\n' "$C_BOLD" "$C_RESET"
  for ((b=0;b<${#BLOCK_SIZE[@]};b++)); do
    free=${BLOCK_SIZE[b]}; printf '  Shelf %d (%4dKB) ' $((b+1)) "$free"
    for p in "${PID[@]}"; do
      [[ ${ALLOC_BLOCK[$p]:--1} == "$b" ]] || continue
      block "4$(( p % 6 + 1 ));97" "P$p ${PROC_SIZE[$p]}"; free=$(( free - PROC_SIZE[$p] ))
    done
    (( free > 0 )) && block "100;97" "free $free"
    echo; step 0.4 "Shelf $((b+1)) has ${free}KB left over. (Enter)"
  done
  for p in "${PID[@]}"; do
    [[ ${ALLOC_BLOCK[$p]:--1} == -1 ]] && { block "41;97" "P$p ${PROC_SIZE[$p]}KB has no room"; echo; }
  done
  return 0
}
fifo_display() {
  local i note
  printf '%sPage slots%s\n' "$C_BOLD" "$C_RESET"
  for ((i=0;i<${#REFSTR[@]};i++)); do
    printf '  page %-3s ' "${REFSTR[i]}"
    if [[ ${STATUS[i]} == HIT ]]; then block "42;30" "HIT  "; note="Already in RAM."
    else block "41;97" "FAULT"; note="Not in RAM, so it had to be loaded."; fi
    printf '  RAM: %s\n' "${FRAME_STATE[i]}"; step 0.25 "$note (Enter)"
  done
  printf 'Faults: %s   Hits: %s\n' "$FAULTS" "$HITS"
}
lru_display() { fifo_display; }
lfu_display() { fifo_display; }

# ---- city map and mission screen --------------------------------------------
city_map() { # districts change color from your chapter results
  local names=(Hospital Water Rooms Traffic Power) ch s _
  local -a st=(0 0 0 0 0)
  if [[ -f $DATA_DIR/journey.txt ]]; then
    while IFS='|' read -r ch s _; do
      (( ch <= 5 && ch < PLAYER_CHAPTER )) && st[ch-1]=$s
    done < "$DATA_DIR/journey.txt"
  fi
  printf '  City: '
  for ch in 0 1 2 3 4; do
    case ${st[ch]} in
      3) block "42;30" "${names[ch]} OK" ;; 2) block "43;30" "${names[ch]} WEAK" ;;
      1) block "41;97" "${names[ch]} DOWN" ;; *) block "100;97" "${names[ch]} ?" ;;
    esac
    (( ch == 2 )) && printf '\n        '
  done
  printf '\n\n'
}
brief() { # fills BRIEF and HINT for the menu title
  local i p line
  BRIEF=(); HINT=""
  case "$1" in
    *[Ss]cheduler*)
      HINT="A queue at a shop. FCFS: arrival order. SJF: quickest first. Round Robin: short turns. Priority: smallest number first."
      BRIEF+=("Job  Arrives  Needs  Priority")
      for ((i=0;i<${#PID[@]};i++)); do
        printf -v line 'P%-4s %-8s %-6s %s' "${PID[i]}" "${AT[i]}" "${BT[i]}" "${PRI[i]:--}"; BRIEF+=("$line")
      done ;;
    *[Aa]llocat*)
      HINT="Boxes on shelves. First: first shelf that fits. Best: tightest shelf. Worst: biggest shelf."
      BRIEF+=("Shelves (KB): ${BLOCK_SIZE[*]}")
      line="Jobs (KB):"; for p in "${!PROC_SIZE[@]}"; do line+=" P$p=${PROC_SIZE[$p]}"; done; BRIEF+=("$line") ;;
    *"a path"*)
      HINT="MFT: fixed rooms, the boss cannot split them. MVT: flexible space, +50 score, harder boss."
      BRIEF+=("Pick how memory is divided. This changes the boss fight.") ;;
    *[Pp]age*|*pager*)
      HINT="A small desk. FIFO: remove the oldest book. LRU: longest unused. LFU: least used."
      BRIEF+=("Pages wanted: ${REFSTR[*]}" "RAM slots: $FRAMES") ;;
  esac
}
menu_select() {
  local title=$1 sel=0 i; shift
  [[ $title == KERNEL* ]] && (( PLAYER_CHAPTER > 1 )) && sel=1 # preselect Continue
  local -a items=("$@")
  brief "$title"
  [[ -n $HINT ]] && items+=("Hint")
  while true; do
    clear; draw_chrome; goto 4 1
    [[ -n $HINT || $title == KERNEL* ]] && city_map
    printf '  %s%s%s\n' "$C_BOLD" "$title" "$C_RESET"
    (( ${#BRIEF[@]} )) && printf '    %s\n' "${BRIEF[@]}"
    echo
    for ((i=0;i<${#items[@]};i++)); do
      if (( i == sel )); then printf '  %s> %s%s\n' "$C_CYAN$C_BOLD" "${items[i]}" "$C_RESET"
      else printf '    %s\n' "${items[i]}"; fi
    done
    printf '  %ss = slow motion %s%s\n' "$C_DIM" "$([[ $SLOW == 1 ]] && echo ON || echo OFF)" "$C_RESET"
    read_key
    case "$KEY" in
      UP|k) (( sel > 0 )) && sel=$((sel-1)) ;;
      DOWN|j) (( sel < ${#items[@]}-1 )) && sel=$((sel+1)) ;;
      s|S) SLOW=$(( 1 - SLOW )) ;;
      ENTER|" ")
        if [[ -n $HINT ]] && (( sel == ${#items[@]}-1 )); then dialog "Hint" "$HINT"
        else MENU_RESULT=$sel; return 0; fi ;;
      Q|ESC) # a game choice cannot be skipped by accident
        [[ -n $HINT && -t 0 ]] || { MENU_RESULT=-1; return 0; } ;;
    esac
  done
}

# ---- consequences and stars -------------------------------------------------
# Runs at the end of each chapter and can read that chapter's local results.
chapter_outro() {
  local stars=3 loss=0 why="Great choice." n
  case $1 in
    1) if num_gt "$chosen_wt" "$minwt"; then stars=2; loss=10; why="Jobs waited $chosen_wt. The best was $minwt."; fi ;;
    2) if (( c_un > 0 )); then stars=1; loss=$(( c_un * 10 )); why="$c_un process(es) found no room."; fi ;;
    3) if [[ $CH3_CHOICE == mvt ]]; then player_add_score 50; why="Flexible memory: +50 score, but the boss can split it."
       else why="Fixed walls: the boss cannot split your memory."; fi ;;
    4) n=$(( chosen_faults - opt_faults ))
       if (( n > 0 )); then stars=$(( n > 1 ? 1 : 2 )); loss=$(( n * 10 )); why="$n more page fault(s) than the best possible."; fi ;;
    5) why="Overload handled on $CH5_TIER." ;;
    6) why="The boss fight is over." ;;
  esac
  (( loss > 0 )) && player_damage "$loss"
  local s="***"; (( stars == 2 )) && s="**-"; (( stars == 1 )) && s="*--"
  clear; draw_chrome; goto 4 1
  card "Chapter $1 result  $s" "$why" "HP lost: $loss    HP now: $PLAYER_HP" "Score: $PLAYER_SCORE"
  wait_enter
  (( $1 == 1 )) && : > "$DATA_DIR/journey.txt"
  printf '%s|%s|%s|%s\n' "$1" "$stars" "$PLAYER_HP" "$why" >> "$DATA_DIR/journey.txt"
  write_report ""
  outro_orig "$1"
}
boss_mutate_r2_safe() {
  if [[ $(player_get_decision ch3_choice) == mft ]]; then echo "Your MFT walls blocked the split!"; else split_orig; fi
}

# ---- HTML report ------------------------------------------------------------
write_report() {
  local ch stars hp why
  {
    echo '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Kernel Quest journey</title>'
    echo '<style>:root{color-scheme:light dark}body{font:16px/1.5 system-ui,sans-serif;max-width:700px;margin:auto;padding:16px}section{margin:20px 0}meter{width:100%;height:22px}b{font-size:1.2em}</style>'
    echo "<h1>Your Kernel Quest journey</h1>"
    while IFS='|' read -r ch stars hp why; do
      echo "<section><b>Chapter $ch: $stars of 3 stars</b><br>$why<br><meter min=0 max=100 low=40 high=70 optimum=100 value=$hp></meter> HP $hp</section>"
    done < "$DATA_DIR/journey.txt"
    [[ -n $1 ]] && echo "<h2>Ending: ${1//_/ }</h2>"
  } > report.html
}
ending() {
  [[ -f $DATA_DIR/journey.txt ]] && write_report "$1"
  ending_orig "$1"
  dialog "Your journey" "Open report.html in a browser to see your choices."
}
