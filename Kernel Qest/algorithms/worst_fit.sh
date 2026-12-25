#!/usr/bin/env bash
# worst_fit.sh — Worst Fit contiguous allocation.

worst_fit_run() {
  local nb=${#BLOCK_SIZE[@]}; local np=${#PID[@]}; local i j
  local -a used=(); for ((i=0;i<nb;i++)); do used[i]=0; done
  ALLOC_BLOCK=(); LEFTOVER=(); INT_FRAG_TOTAL=0; UNALLOCATED_COUNT=0; LARGEST_FREE=0
  for ((i=0;i<np;i++)); do
    local p="${PID[i]}"; local sz="${PROC_SIZE[$p]:-50}"; local best=-1
    for ((j=0;j<nb;j++)); do
      (( used[j]==1 )) && continue; (( BLOCK_SIZE[j] < sz )) && continue
      if (( best == -1 )) || (( BLOCK_SIZE[j] > BLOCK_SIZE[best] )); then best=$j; fi
    done
    if (( best >= 0 )); then
      used[best]=1; ALLOC_BLOCK[$p]="$best"
      local left=$(( BLOCK_SIZE[best] - sz )); LEFTOVER[$p]="$left"
      INT_FRAG_TOTAL=$((INT_FRAG_TOTAL+left))
    else
      ALLOC_BLOCK[$p]="-1"; LEFTOVER[$p]=0; UNALLOCATED_COUNT=$((UNALLOCATED_COUNT+1))
    fi
  done
  for ((i=0;i<nb;i++)); do
    if (( used[i]==0 && BLOCK_SIZE[i] > LARGEST_FREE )); then LARGEST_FREE="${BLOCK_SIZE[i]}"; fi
  done
}

worst_fit_display() { first_fit_display; }
