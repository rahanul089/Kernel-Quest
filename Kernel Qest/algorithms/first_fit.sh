#!/usr/bin/env bash
# first_fit.sh — First Fit contiguous allocation.

memory_map() {
  local i
  printf '%sMemory map:%s\n' "$C_BOLD" "$C_RESET"
  for ((i=0;i<${#BLOCK_SIZE[@]};i++)); do
    local pid="" p
    for p in "${PID[@]}"; do
      if [[ "${ALLOC_BLOCK[$p]:-}" == "$i" ]]; then pid="$p"; break; fi
    done
    if [[ -n "$pid" ]]; then
      printf '  BLOCK %d: %s[P%s - %d KB]%s (leftover: %d KB)\n' \
        $((i+1)) "$C_GREEN" "$pid" "${PROC_SIZE[$pid]:-0}" "$C_RESET" "${LEFTOVER[$pid]:-0}"
    else
      printf '  BLOCK %d: %s[ FREE - %d KB ]%s\n' $((i+1)) "$C_DIM" "${BLOCK_SIZE[$i]}" "$C_RESET"
    fi
  done
}

first_fit_run() {
  local nb=${#BLOCK_SIZE[@]}; local np=${#PID[@]}; local i j
  local -a used=(); for ((i=0;i<nb;i++)); do used[i]=0; done
  ALLOC_BLOCK=(); LEFTOVER=(); INT_FRAG_TOTAL=0; UNALLOCATED_COUNT=0; LARGEST_FREE=0
  for ((i=0;i<np;i++)); do
    local p="${PID[i]}"; local sz="${PROC_SIZE[$p]:-50}"; local placed=-1
    for ((j=0;j<nb;j++)); do
      if (( used[j]==0 && BLOCK_SIZE[j] >= sz )); then placed=$j; break; fi
    done
    if (( placed >= 0 )); then
      used[placed]=1; ALLOC_BLOCK[$p]="$placed"
      local left=$(( BLOCK_SIZE[placed] - sz )); LEFTOVER[$p]="$left"
      INT_FRAG_TOTAL=$(( INT_FRAG_TOTAL + left ))
    else
      ALLOC_BLOCK[$p]="-1"; LEFTOVER[$p]=0; UNALLOCATED_COUNT=$((UNALLOCATED_COUNT+1))
    fi
  done
  for ((i=0;i<nb;i++)); do
    if (( used[i]==0 && BLOCK_SIZE[i] > LARGEST_FREE )); then LARGEST_FREE="${BLOCK_SIZE[i]}"; fi
  done
}

first_fit_display() {
  memory_map
  printf 'Internal frag total: %s KB  Unallocated: %s  Largest free: %s KB\n' \
    "$INT_FRAG_TOTAL" "$UNALLOCATED_COUNT" "$LARGEST_FREE"
}
