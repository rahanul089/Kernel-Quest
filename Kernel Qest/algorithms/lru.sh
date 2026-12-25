#!/usr/bin/env bash
# lru.sh — Least Recently Used.

lru_run() {
  local frames="$FRAMES" n=${#REFSTR[@]}
  local -a frame_pages=() last_used=()
  FAULTS=0; HITS=0; FRAME_STATE=(); STATUS=(); local i j
  for ((i=0;i<n;i++)); do
    local ref="${REFSTR[i]}"; local found=-1
    for ((j=0;j<${#frame_pages[@]};j++)); do
      if [[ "${frame_pages[j]}" == "$ref" ]]; then found=$j; break; fi
    done
    if (( found >= 0 )); then
      HITS=$((HITS+1)); STATUS[i]="HIT"; last_used[found]="$i"
    else
      FAULTS=$((FAULTS+1)); STATUS[i]="FAULT"
      if (( ${#frame_pages[@]} < frames )); then
        frame_pages+=("$ref"); last_used+=("$i")
      else
        local victim=0
        for ((j=1;j<${#frame_pages[@]};j++)); do
          (( last_used[j] < last_used[victim] )) && victim=$j
        done
        frame_pages[victim]="$ref"; last_used[victim]="$i"
      fi
    fi
    FRAME_STATE[i]="${frame_pages[*]}"
  done
  HIT_RATIO="$(safe_ratio "$HITS" "$n")"; FAULT_RATIO="$(safe_ratio "$FAULTS" "$n")"
}
lru_display() { fifo_display; }
