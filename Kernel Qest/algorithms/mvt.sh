#!/usr/bin/env bash
# mvt.sh — Multiprogramming with a Variable number of Tasks.
# Dynamic regions; release merges with BOTH neighbours (fixed double-merge index bug).

MVT_REGIONS_START=()
MVT_REGIONS_SIZE=()
MVT_REGIONS_PID=()

mvt_init() {
  MVT_REGIONS_START=(0)
  MVT_REGIONS_SIZE=("$1")
  MVT_REGIONS_PID=("")
}

mvt_free_total() {
  local i t=0
  for ((i=0;i<${#MVT_REGIONS_SIZE[@]};i++)); do
    [[ -z "${MVT_REGIONS_PID[i]}" ]] && t=$(( t + MVT_REGIONS_SIZE[i] ))
  done
  echo "$t"
}
mvt_largest_free() {
  local i b=0
  for ((i=0;i<${#MVT_REGIONS_SIZE[@]};i++)); do
    [[ -z "${MVT_REGIONS_PID[i]}" ]] || continue
    (( MVT_REGIONS_SIZE[i] > b )) && b="${MVT_REGIONS_SIZE[i]}"
  done
  echo "$b"
}
mvt_free_region_count() {
  local i c=0
  for ((i=0;i<${#MVT_REGIONS_SIZE[@]};i++)); do
    [[ -z "${MVT_REGIONS_PID[i]}" ]] && c=$((c+1))
  done
  echo "$c"
}

# Rebuild arrays with a single splice: remove index $1..$2 (inclusive) and
# optionally insert a merged region. Simple and index-safe.
_mvt_splice_merge() {
  local lo="$1" hi="$2" new_size="$3"
  local -a S=() Z=() P=()
  local k
  for ((k=0;k<lo;k++)); do
    S+=("${MVT_REGIONS_START[k]}"); Z+=("${MVT_REGIONS_SIZE[k]}"); P+=("${MVT_REGIONS_PID[k]}")
  done
  S+=("${MVT_REGIONS_START[lo]}"); Z+=("$new_size"); P+=("")
  for ((k=hi+1;k<${#MVT_REGIONS_START[@]};k++)); do
    S+=("${MVT_REGIONS_START[k]}"); Z+=("${MVT_REGIONS_SIZE[k]}"); P+=("${MVT_REGIONS_PID[k]}")
  done
  MVT_REGIONS_START=("${S[@]}"); MVT_REGIONS_SIZE=("${Z[@]}"); MVT_REGIONS_PID=("${P[@]}")
}

mvt_alloc() {
  local pid="$1" sz="$2" i
  for ((i=0;i<${#MVT_REGIONS_SIZE[@]};i++)); do
    [[ -n "${MVT_REGIONS_PID[i]}" ]] && continue
    if (( MVT_REGIONS_SIZE[i] >= sz )); then
      local start="${MVT_REGIONS_START[i]}" rsize="${MVT_REGIONS_SIZE[i]}"
      if (( rsize == sz )); then
        MVT_REGIONS_PID[i]="$pid"
      else
        MVT_REGIONS_PID[i]="$pid"; MVT_REGIONS_SIZE[i]="$sz"
        local ns=$(( start + sz )); local nsz=$(( rsize - sz ))
        local -a S=() Z=() P=()
        local k
        for ((k=0;k<=i;k++)); do S+=("${MVT_REGIONS_START[k]}"); Z+=("${MVT_REGIONS_SIZE[k]}"); P+=("${MVT_REGIONS_PID[k]}"); done
        S+=("$ns"); Z+=("$nsz"); P+=("")
        for ((k=i+1;k<${#MVT_REGIONS_START[@]};k++)); do S+=("${MVT_REGIONS_START[k]}"); Z+=("${MVT_REGIONS_SIZE[k]}"); P+=("${MVT_REGIONS_PID[k]}"); done
        MVT_REGIONS_START=("${S[@]}"); MVT_REGIONS_SIZE=("${Z[@]}"); MVT_REGIONS_PID=("${P[@]}")
      fi
      ALLOC_BLOCK["$pid"]="$i"
      return 0
    fi
  done
  ALLOC_BLOCK["$pid"]="-1"; return 1
}

# Release pid and merge with both free neighbours using a single splice.
mvt_release() {
  local pid="$1" i
  for ((i=0;i<${#MVT_REGIONS_PID[@]};i++)); do
    if [[ "${MVT_REGIONS_PID[i]}" == "$pid" ]]; then
      local lo="$i" hi="$i"
      local merged="${MVT_REGIONS_SIZE[i]}"
      # merge with next free region
      if (( i+1 < ${#MVT_REGIONS_PID[@]} )) && [[ -z "${MVT_REGIONS_PID[i+1]}" ]]; then
        merged=$(( merged + MVT_REGIONS_SIZE[i+1] )); hi=$((i+1))
      fi
      # merge with previous free region
      if (( i-1 >= 0 )) && [[ -z "${MVT_REGIONS_PID[i-1]}" ]]; then
        merged=$(( merged + MVT_REGIONS_SIZE[i-1] )); lo=$((i-1))
      fi
      _mvt_splice_merge "$lo" "$hi" "$merged"
      return 0
    fi
  done
  return 1
}

mvt_display() {
  printf '%sMVT regions:%s\n' "$C_BOLD" "$C_RESET"
  local i
  for ((i=0;i<${#MVT_REGIONS_SIZE[@]};i++)); do
    local label
    if [[ -z "${MVT_REGIONS_PID[i]}" ]]; then label="${C_DIM}[ FREE ]${C_RESET}"
    else label="${C_GREEN}[P${MVT_REGIONS_PID[i]}]${C_RESET}"; fi
    printf '  %s start=%d size=%d\n' "$label" "${MVT_REGIONS_START[i]}" "${MVT_REGIONS_SIZE[i]}"
  done
  printf 'Free total: %s  Regions: %s  Largest: %s\n' \
    "$(mvt_free_total)" "$(mvt_free_region_count)" "$(mvt_largest_free)"
}
