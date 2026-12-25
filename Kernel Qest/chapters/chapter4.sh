#!/usr/bin/env bash
# chapter4.sh — page replacement.

ch4_load_fragment() {
  local idx="$1" i=0 line
  while IFS= read -r line; do
    if (( i == idx )); then printf '%s' "$line"; return; fi
    i=$((i+1))
  done < "$FRAG_FILE"
  printf 'a lost fragment'
}

opt_run() {
  local frames="$FRAMES" n=${#REFSTR[@]}
  local -a frame_pages=()
  FAULTS=0; HITS=0; FRAME_STATE=(); STATUS=(); local i j k
  for ((i=0;i<n;i++)); do
    local ref="${REFSTR[i]}"; local found=-1
    for ((j=0;j<${#frame_pages[@]};j++)); do
      if [[ "${frame_pages[j]}" == "$ref" ]]; then found=$j; break; fi
    done
    if (( found >= 0 )); then
      HITS=$((HITS+1)); STATUS[i]="HIT"
    else
      FAULTS=$((FAULTS+1)); STATUS[i]="FAULT"
      if (( ${#frame_pages[@]} < frames )); then
        frame_pages+=("$ref")
      else
        local victim=0 best_next=-1
        for ((j=0;j<${#frame_pages[@]};j++)); do
          local next=-1
          for ((k=i+1;k<n;k++)); do
            if [[ "${REFSTR[k]}" == "${frame_pages[j]}" ]]; then next=$k; break; fi
          done
          if (( next == -1 )); then victim=$j; break; fi
          if (( next > best_next )); then best_next=$next; victim=$j; fi
        done
        frame_pages[victim]="$ref"
      fi
    fi
    FRAME_STATE[i]="${frame_pages[*]}"
  done
  HIT_RATIO="$(safe_ratio "$HITS" "$n")"; FAULT_RATIO="$(safe_ratio "$FAULTS" "$n")"
}
opt_display() { fifo_display; }

chapter4_main() {
  chapter_intro 4
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 4: THE MISSING DATA  $C_RESET"
  printf '\n'
  FRAMES=3; REFSTR=(1 2 3 1 4 2 5)
  printf '%sReference string:%s 1 2 3 1 4 2 5   Frames: 3\n\n' "$C_BOLD" "$C_RESET"
  menu_select "Choose a page replacement algorithm" "FIFO" "LRU" "LFU"
  case "$MENU_RESULT" in
    0) CH4_ALGO="fifo" ;; 1) CH4_ALGO="lru" ;; 2) CH4_ALGO="lfu" ;; *) CH4_ALGO="fifo" ;;
  esac
  case "$CH4_ALGO" in
    fifo) fifo_run ;; lru) lru_run ;; lfu) lfu_run ;;
  esac
  clear; draw_chrome; goto 4 1
  printf '%sYour choice: %s%s\n\n' "$C_BOLD" "$CH4_ALGO" "$C_RESET"
  fifo_display

  local idx=0 i
  for ((i=0;i<${#STATUS[@]};i++)); do
    if [[ "${STATUS[i]}" == "FAULT" ]]; then
      local frag; frag="$(ch4_load_fragment "$idx")"
      fragment_lost "$frag"; player_lose_fragment "$idx"; idx=$((idx+1))
    fi
  done

  local chosen_faults="$FAULTS"
  opt_run; local opt_faults="$FAULTS"

  local score=100
  if (( chosen_faults == opt_faults )); then
    score=$((score+60)); player_unlock_achievement "zero_fault"
  fi
  if [[ "$CH4_ALGO" == "lfu" ]]; then
    score=$((score+40)); player_unlock_achievement "archivist"
  fi
  local extra_lost=$(( chosen_faults - opt_faults ))
  (( extra_lost > 0 )) && score=$(( score - 5 * extra_lost ))
  (( score < 0 )) && score=0
  printf '\n%sOPT minimum faults: %s  Your faults: %s  Score: %d%s\n' \
    "$C_BOLD" "$opt_faults" "$chosen_faults" "$score" "$C_RESET"

  player_add_score "$score"
  player_set_decision ch4_algorithm "$CH4_ALGO"
  player_mark_completed "page_${CH4_ALGO}"
  if [[ "$PLAYER_COMPLETED" == *page_fifo* && "$PLAYER_COMPLETED" == *page_lru* && "$PLAYER_COMPLETED" == *page_lfu* ]]; then
    player_unlock_achievement "page_guardian"
  fi
  save_game
  chapter_outro 4
  PLAYER_CHAPTER=5; save_game
  router_pop
}
