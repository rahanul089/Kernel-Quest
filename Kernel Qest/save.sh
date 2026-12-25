#!/usr/bin/env bash
# save.sh — atomic, validated save/load.

save_exists()        { [[ -f "$SAVE_FILE" ]]; }
save_validate_name() {
  local n="$1"
  [[ ${#n} -ge 1 && ${#n} -le 24 && "$n" =~ ^[A-Za-z0-9\ ]+$ ]]
}

load_game() {
  player_init
  [[ -f "$SAVE_FILE" ]] || return 0
  local key value
  while IFS='=' read -r key value; do
    [[ -z "$key" || "$key" =~ ^# ]] && continue
    case "$key" in
      name)         save_validate_name "$value" && PLAYER_NAME="$value" ;;
      hp)           is_int "$value" && (( value>=0 && value<=100 )) && PLAYER_HP="$value" ;;
      energy)       is_int "$value" && (( value>=0 && value<=100 )) && PLAYER_ENERGY="$value" ;;
      score)        is_int "$value" && (( value>=0 ))              && PLAYER_SCORE="$value" ;;
      chapter)      is_int "$value" && (( value>=1 && value<=6 ))  && PLAYER_CHAPTER="$value" ;;
      completed)    [[ "$value" =~ ^[a-z0-9_,]*$ ]] && PLAYER_COMPLETED="$value" ;;
      achievements) [[ "$value" =~ ^[a-z0-9_,]*$ ]] && PLAYER_ACHIEVEMENTS="$value" ;;
      fragments_preserved) is_int "$value" && PLAYER_FRAGMENTS_PRESERVED="$value" ;;
      fragments_lost)      is_int "$value" && PLAYER_FRAGMENTS_LOST="$value" ;;
      lost_fragment_indices) [[ "$value" =~ ^[0-9_,]*$ ]] && PLAYER_LOST_FRAG_INDICES="$value" ;;
      *) : ;;
    esac
  done < "$SAVE_FILE"
  player_clamp
  DECISIONS=()
  if [[ -f "$DEC_FILE" ]]; then
    while IFS='=' read -r key value; do
      case "$key" in
        ch1_algorithm) [[ "$value" =~ ^(fcfs|sjf|round_robin|priority)$ ]] && DECISIONS["$key"]="$value" ;;
        ch2_strategy)  [[ "$value" =~ ^(first|best|worst)$ ]]             && DECISIONS["$key"]="$value" ;;
        ch3_choice)    [[ "$value" =~ ^(mft|mvt)$ ]]                      && DECISIONS["$key"]="$value" ;;
        ch4_algorithm) [[ "$value" =~ ^(fifo|lru|lfu)$ ]]                 && DECISIONS["$key"]="$value" ;;
      esac
    done < "$DEC_FILE"
  fi
}

save_game() {
  mkdir -p "$DATA_DIR"
  local tmp="$DATA_DIR/savegame.tmp"
  {
    echo "name=$PLAYER_NAME"; echo "hp=$PLAYER_HP"; echo "energy=$PLAYER_ENERGY"
    echo "score=$PLAYER_SCORE"; echo "chapter=$PLAYER_CHAPTER"
    echo "completed=$PLAYER_COMPLETED"; echo "achievements=$PLAYER_ACHIEVEMENTS"
    echo "fragments_preserved=$PLAYER_FRAGMENTS_PRESERVED"
    echo "fragments_lost=$PLAYER_FRAGMENTS_LOST"
    echo "lost_fragment_indices=$PLAYER_LOST_FRAG_INDICES"
  } > "$tmp"
  [[ -f "$SAVE_FILE" ]] && cp "$SAVE_FILE" "$DATA_DIR/savegame.bak"
  mv "$tmp" "$SAVE_FILE"
  local dtmp="$DATA_DIR/decisions.tmp"
  : > "$dtmp"
  local k
  for k in ch1_algorithm ch2_strategy ch3_choice ch4_algorithm; do
    [[ -n "${DECISIONS[$k]:-}" ]] && echo "$k=${DECISIONS[$k]}" >> "$dtmp"
  done
  mv "$dtmp" "$DEC_FILE"
}
backup_save() { [[ -f "$SAVE_FILE" ]] && cp "$SAVE_FILE" "$DATA_DIR/savegame.bak"; }
