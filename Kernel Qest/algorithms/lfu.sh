#!/usr/bin/env bash
# lfu.sh — Least Frequently Used; tie-break: least recently used among equals.

lfu_run() {
  local frames="$FRAMES" n=${#REFSTR[@]}
  local -a frame_pages=() counts=() last_used=()
  FAULTS=0; HITS=0; FRAME_STATE=(); STATUS=(); local i j
  for ((i=0;i<n;i++)); do
    local ref="${REFSTR[i]}"; local found=-1
    for ((j=0;j<${#frame_pages[@]};j++)); do
      if [[ "${frame_pages[j]}" == "$ref" ]]; then found=$j; break; fi
    done
    if (( found >= 0 )); then
      HITS=$((HITS+1)); STATUS[i]="HIT"
      counts[found]=$(( counts[found] + 1 )); last_used[found]="$i"
    else
      FAULTS=$((FAULTS+1)); STATUS[i]="FAULT"
      if (( ${#frame_pages[@]} < frames )); then
        frame_pages+=("$ref"); counts+=(1); last_used+=("$i")
      else
        local victim=0
        for ((j=1;j<${#frame_pages[@]};j++)); do
          if (( counts[j] < counts[victim] )) || \
             (( counts[j] == counts[victim] && last_used[j] < last_used[victim] )); then
            victim=$j
          fi
        done
        frame_pages[victim]="$ref"; counts[victim]=1; last_used[victim]="$i"
      fi
    fi
    FRAME_STATE[i]="${frame_pages[*]}"
  done
  HIT_RATIO="$(safe_ratio "$HITS" "$n")"; FAULT_RATIO="$(safe_ratio "$FAULTS" "$n")"
}
lfu_display() { fifo_display; }
