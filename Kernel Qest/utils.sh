#!/usr/bin/env bash
# utils.sh — validation, safe math, string helpers.

is_int()          { [[ "$1" =~ ^-?[0-9]+$ ]]; }
is_positive_int() { [[ "$1" =~ ^[0-9]+$ ]] && [[ "$1" -gt 0 ]]; }
is_nonneg_int()   { [[ "$1" =~ ^[0-9]+$ ]]; }

num_lt() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0 <  b+0)}'; }
num_le() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0 <= b+0)}'; }
num_gt() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0 >  b+0)}'; }
num_ge() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0 >= b+0)}'; }
num_eq() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0 == b+0)}'; }

safe_avg() {
  local sum="$1" count="$2"
  awk -v s="$sum" -v c="$count" 'BEGIN{ if(c==0) printf "0.00"; else printf "%.2f", s/c }'
}
safe_ratio() {
  local n="$1" d="$2"
  awk -v n="$n" -v d="$d" 'BEGIN{ if(d==0) printf "0.00"; else printf "%.2f", n/d }'
}
abs() { local n="$1"; (( n < 0 )) && n=$((-n)); echo "$n"; }

clamp_str() {
  local s="$1" w="$2"
  if [[ "${#s}" -le "$w" ]]; then printf '%s' "$s"
  else printf '%s…' "${s:0:$((w-1))}"; fi
}

strip_ansi() {
  awk '{ gsub(/\033\[[0-9;]*m/, ""); printf "%s", $0 }' <<<"$1"
}

read_safe() {
  local prompt="$1" def="${2:-}" val
  printf '%s' "$prompt" >&2
  IFS= read -r val || val=""
  [[ -z "$val" ]] && val="$def"
  printf '%s' "$val"
}

read_int_safe() {
  local prompt="$1" def="$2" min="$3" max="$4" val
  while true; do
    printf '%s' "$prompt" >&2
    IFS= read -r val || val=""
    [[ -z "$val" ]] && val="$def"
    if is_int "$val" && (( val >= min && val <= max )); then
      printf '%s' "$val"; return 0
    fi
    printf '%s  Invalid. Enter %s..%s.%s\n' "$C_RED" "$min" "$max" "$C_RESET" >&2
  done
}

confirm() {
  local ans; printf '%s [y/N] ' "$1" >&2
  IFS= read -r ans || ans="n"
  [[ "$ans" =~ ^[Yy]$ ]]
}
