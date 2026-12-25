#!/usr/bin/env bash
# ui.sh — terminal chrome, boxes, menus, animation.

term_size() {
  TERM_COLS="$(tput cols  2>/dev/null || echo 80)"
  TERM_ROWS="$(tput lines 2>/dev/null || echo 24)"
  [[ "$TERM_COLS" -lt 40 ]] && TERM_COLS=40
  [[ "$TERM_ROWS" -lt 12 ]] && TERM_ROWS=12
}
goto()          { printf '\033[%s;%sH' "$1" "$2"; }
hide_cursor()   { tput civis 2>/dev/null || printf '\033[?25l'; }
show_cursor()   { tput cnorm 2>/dev/null || printf '\033[?25h'; }
set_scroll_region()   { printf '\033[%s;%sr' "$1" "$2"; }
reset_scroll_region() { printf '\033[r'; }

box_top() {
  local w="$1" title="${2:-}"; local inner=$((w-2))
  if [[ -n "$title" ]]; then
    local t; t="$(clamp_str "$title" $((inner-2)))"
    local pad=$((inner-2-${#t})); local left=$((pad/2)); local right=$((pad-left))
    printf '%s%s%s %s %s%s%s\n' "$C_CYAN" "$BOX_TL" \
      "$(printf '%*s' "$left"  '' | tr ' ' "$BOX_H")" "$t" \
      "$(printf '%*s' "$right" '' | tr ' ' "$BOX_H")$BOX_TR" "$C_RESET"
  else
    printf '%s%s%s%s\n' "$C_CYAN" "$BOX_TL" \
      "$(printf '%*s' "$inner" '' | tr ' ' "$BOX_H")$BOX_TR" "$C_RESET"
  fi
}
box_row() {
  local w="$1" text="$2"; local inner=$((w-2))
  local t; t="$(clamp_str "$text" "$inner")"
  printf '%s%s%s %-*s %s%s\n' "$C_CYAN" "$BOX_V" "$C_RESET" "$inner" "$t" \
    "$C_CYAN" "$BOX_V$C_RESET"
}
box_bottom() {
  local w="$1"; local inner=$((w-2))
  printf '%s%s%s%s\n' "$C_CYAN" "$BOX_BL" \
    "$(printf '%*s' "$inner" '' | tr ' ' "$BOX_H")$BOX_BR" "$C_RESET"
}
center() {
  local s="$1" w="${TERM_COLS:-80}"
  local pad=$(( (w - ${#s}) / 2 )); [[ $pad -lt 0 ]] && pad=0
  printf '%*s%s\n' "$pad" '' "$s"
}

draw_chrome() {
  term_size
  local title="KERNEL QUEST: THE LAST SYSTEM"
  local left="  $C_BOLD$C_CYAN$title$C_RESET"
  local right=""
  if [[ -n "${PLAYER_HP:-}" ]]; then
    right="$C_RED${ICON_HEART}:${PLAYER_HP}$C_RESET $C_YELLOW${ICON_BOLT}:${PLAYER_ENERGY}$C_RESET $C_GREEN SCORE:${PLAYER_SCORE}$C_RESET"
  fi
  goto 1 1; printf '\033[2K%s' "$left"
  local rlen; rlen="$(strip_ansi "$right")"
  local col=$(( TERM_COLS - ${#rlen} - 1 )); [[ $col -lt 1 ]] && col=1
  goto 1 "$col"; printf '%s' "$right"
  goto 2 1; printf '\033[2K%s' "$C_DIM$(printf '%*s' "$TERM_COLS" '' | tr ' ' '─')$C_RESET"
  goto $(( TERM_ROWS - 1 )) 1; printf '\033[2K%s' "$C_DIM$(printf '%*s' "$TERM_COLS" '' | tr ' ' '─')$C_RESET"
  goto "$TERM_ROWS" 1; printf '\033[2K%s' "$C_MUTED  ↑↓/jk move  Enter select  q/ESC back$C_RESET"
  set_scroll_region 3 $(( TERM_ROWS - 2 ))
  goto 3 1
}

card() {
  local title="$1"; shift
  local w=$(( TERM_COLS - 4 )); [[ $w -gt 76 ]] && w=76
  box_top "$w" "$title"
  local line
  for line in "$@"; do box_row "$w" "$line"; done
  box_bottom "$w"
}

progress_bar() {
  local v="$1" m="$2" w="${3:-20}" color="${4:-$C_OK}"
  [[ "$m" -le 0 ]] && m=1
  local filled=$(( v * w / m )); [[ $filled -gt $w ]] && filled=$w; [[ $filled -lt 0 ]] && filled=0
  printf '%s[' "$C_DIM"
  printf '%s%s' "$color" "$(printf '%*s' "$filled" '' | tr ' ' '#')"
  printf '%s%s' "$C_DIM" "$(printf '%*s' $((w-filled)) '' | tr ' ' '.')"
  printf ']%s' "$C_RESET"
}

badge() { printf '%s[%s]%s' "$2" "$1" "$C_RESET"; }

KQ_SCRIPT_MODE=0; KQ_SCRIPT_FILE=""; KQ_SCRIPT_INDEX=1

script_init() {
  if [[ -n "${KQ_SCRIPT:-}" && -f "${KQ_SCRIPT}" ]]; then
    KQ_SCRIPT_MODE=1; KQ_SCRIPT_FILE="$KQ_SCRIPT"; KQ_SCRIPT_INDEX=1
  fi
}

read_key() {
  if [[ $KQ_SCRIPT_MODE -eq 1 ]]; then
    local line; line="$(sed -n "${KQ_SCRIPT_INDEX}p" "$KQ_SCRIPT_FILE")"
    KQ_SCRIPT_INDEX=$((KQ_SCRIPT_INDEX+1))
    case "$line" in
      UP|DOWN|LEFT|RIGHT|ENTER|ESC|Q) KEY="$line" ;;
      "") KEY="ENTER" ;;
      *)  KEY="${line:0:1}" ;;
    esac
    return 0
  fi
  local ch
  IFS= read -rsn1 ch || { KEY="ESC"; return 0; }
  case "$ch" in
    $'\x1b')
      local c2 c3
      IFS= read -rsn1 -t 0.05 c2 || { KEY="ESC"; return 0; }
      if [[ "$c2" == "[" ]]; then
        IFS= read -rsn1 -t 0.05 c3 || { KEY="ESC"; return 0; }
        case "$c3" in
          A) KEY="UP";; B) KEY="DOWN";; C) KEY="RIGHT";; D) KEY="LEFT";; *) KEY="ESC";;
        esac
      else KEY="ESC"; fi ;;
    "") KEY="ENTER" ;;
    q|Q) KEY="Q" ;;
    *) KEY="$ch" ;;
  esac
}

menu_select() {
  local title="$1"; shift
  local items=("$@") sel=0 n=$# key
  while true; do
    clear; draw_chrome; goto 4 1
    center "$C_BOLD$title$C_RESET"
    printf '\n'
    local i=0 item
    for item in "${items[@]}"; do
      if [[ $i -eq $sel ]]; then
        printf '  %s> %s%s\n' "$C_CYAN$C_BOLD" "$item" "$C_RESET"
      else
        printf '    %s\n' "$item"
      fi
      i=$((i+1))
    done
    read_key
    case "$KEY" in
      UP|k)   ((sel>0))     && sel=$((sel-1)) ;;
      DOWN|j) ((sel<n-1))   && sel=$((sel+1)) ;;
      ENTER|" ") MENU_RESULT=$sel; return 0 ;;
      Q|ESC) MENU_RESULT=-1; return 0 ;;
    esac
  done
}

wait_enter() {
  printf '\n%s' "$C_MUTED  Press ENTER to continue$C_RESET"
  read_key
}

dialog() {
  local title="$1" msg="$2"
  local w=$(( TERM_COLS - 8 )); [[ $w -gt 70 ]] && w=70
  box_top "$w" "$title"
  local line="" word
  for word in $msg; do
    if [[ $(( ${#line} + ${#word} + 1 )) -gt $(( w - 4 )) ]]; then
      box_row "$w" "$line"; line="$word"
    else
      line="${line:+$line }$word"
    fi
  done
  [[ -n "$line" ]] && box_row "$w" "$line"
  box_bottom "$w"
  printf '\n'
  if [[ $KQ_SCRIPT_MODE -eq 1 ]]; then read_key; else read -rsn1 -p "  Press any key..." || true; fi
  printf '\n'
}

typewriter() {
  local text="$1" delay="${2:-10}" i ch
  if [[ $KQ_SCRIPT_MODE -eq 1 ]] || [[ ! -t 1 ]]; then
    printf '%s\n' "$text"; return
  fi
  for ((i=0;i<${#text};i++)); do
    ch="${text:$i:1}"; printf '%s' "$ch"
    sleep "0.$(printf '%03d' "$delay")" 2>/dev/null || true
  done
  printf '\n'
}

fragment_lost() { printf '%s%s KERNEL forgot: %s%s\n' "$C_RED" "$ICON_FAIL" "$1" "$C_RESET"; }
