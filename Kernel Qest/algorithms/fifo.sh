#!/usr/bin/env bash
# fifo.sh — FIFO page replacement. Shared display used by lru/lfu.

fifo_run() {
  local frames="$FRAMES" n=${#REFSTR[@]}
  local -a fifo_queue=() frame_pages=()
  FAULTS=0; HITS=0; FRAME_STATE=(); STATUS=(); local i j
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
        frame_pages+=("$ref"); fifo_queue+=("$ref")
      else
        local victim="${fifo_queue[0]}"; fifo_queue=("${fifo_queue[@]:1}")
        for ((j=0;j<${#frame_pages[@]};j++)); do
          if [[ "${frame_pages[j]}" == "$victim" ]]; then frame_pages[j]="$ref"; break; fi
        done
        fifo_queue+=("$ref")
      fi
    fi
    FRAME_STATE[i]="${frame_pages[*]}"
  done
  HIT_RATIO="$(safe_ratio "$HITS" "$n")"; FAULT_RATIO="$(safe_ratio "$FAULTS" "$n")"
}
fifo_display() {
  local i
  printf '%sRef | Frames | Status%s\n' "$C_BOLD" "$C_RESET"
  for ((i=0;i<${#REFSTR[@]};i++)); do
    local color="$C_GREEN"; [[ "${STATUS[i]}" == "FAULT" ]] && color="$C_RED"
    printf '  %2s | %-10s | %s%s%s\n' "${REFSTR[i]}" "${FRAME_STATE[i]}" "$color" "${STATUS[i]}" "$C_RESET"
  done
  printf 'Faults: %s  Hits: %s  HitRatio: %s  FaultRatio: %s\n' \
    "$FAULTS" "$HITS" "$HIT_RATIO" "$FAULT_RATIO"
}
