#!/usr/bin/env bash
# mft.sh — Multiprogramming with a Fixed number of Tasks.

mft_run() {
  local nb=${#BLOCK_SIZE[@]}; local np=${#PID[@]}; local i j
  local -a used=(); for ((i=0;i<nb;i++)); do used[i]=0; done
  ALLOC_BLOCK=(); LEFTOVER=(); INT_FRAG_TOTAL=0; UNALLOCATED_COUNT=0
  for ((i=0;i<np;i++)); do
    local p="${PID[i]}"; local sz="${PROC_SIZE[$p]:-50}"; local placed=-1
    for ((j=0;j<nb;j++)); do
      (( used[j]==1 )) && continue
      if (( BLOCK_SIZE[j] >= sz )); then placed=$j; break; fi
    done
    if (( placed >= 0 )); then
      used[placed]=1; ALLOC_BLOCK[$p]="$placed"
      local left=$(( BLOCK_SIZE[placed] - sz )); LEFTOVER[$p]="$left"
      INT_FRAG_TOTAL=$((INT_FRAG_TOTAL+left))
    else
      ALLOC_BLOCK[$p]="-1"; LEFTOVER[$p]=0; UNALLOCATED_COUNT=$((UNALLOCATED_COUNT+1))
    fi
  done
}

mft_display() {
  memory_map
  printf 'MFT internal frag total: %s KB  Rejected: %s\n' \
    "$INT_FRAG_TOTAL" "$UNALLOCATED_COUNT"
}
