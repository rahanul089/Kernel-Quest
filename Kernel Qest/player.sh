#!/usr/bin/env bash
# player.sh — profile, HP/energy/score, achievements, decisions.

PLAYER_NAME="Engineer"
PLAYER_HP=100
PLAYER_ENERGY=100
PLAYER_SCORE=0
PLAYER_CHAPTER=1
PLAYER_COMPLETED=""
PLAYER_ACHIEVEMENTS=""
PLAYER_FRAGMENTS_PRESERVED=0
PLAYER_FRAGMENTS_LOST=0
PLAYER_LOST_FRAG_INDICES=""
declare -A DECISIONS=()

player_init() {
  PLAYER_NAME="Engineer"
  PLAYER_HP=$START_HP; PLAYER_ENERGY=$START_ENERGY; PLAYER_SCORE=0
  PLAYER_CHAPTER=1
  PLAYER_COMPLETED=""; PLAYER_ACHIEVEMENTS=""
  PLAYER_FRAGMENTS_PRESERVED=0; PLAYER_FRAGMENTS_LOST=0
  PLAYER_LOST_FRAG_INDICES=""
  DECISIONS=()
}
player_clamp() {
  (( PLAYER_HP < 0 ))      && PLAYER_HP=0;     (( PLAYER_HP > 100 ))      && PLAYER_HP=100
  (( PLAYER_ENERGY < 0 ))  && PLAYER_ENERGY=0; (( PLAYER_ENERGY > 100 ))  && PLAYER_ENERGY=100
  (( PLAYER_SCORE < 0 ))   && PLAYER_SCORE=0
}
player_add_score()    { PLAYER_SCORE=$(( PLAYER_SCORE + $1 )); player_clamp; }
player_damage()       { PLAYER_HP=$(( PLAYER_HP - $1 )); player_clamp; }
player_heal()         { PLAYER_HP=$(( PLAYER_HP + $1 )); player_clamp; }
player_spend_energy() { PLAYER_ENERGY=$(( PLAYER_ENERGY - $1 )); player_clamp; }

player_has_achievement() { [[ ",$PLAYER_ACHIEVEMENTS," == *",$1,"* ]]; }
player_unlock_achievement() {
  local id="$1"
  if ! player_has_achievement "$id"; then
    PLAYER_ACHIEVEMENTS="${PLAYER_ACHIEVEMENTS:+$PLAYER_ACHIEVEMENTS,}$id"
    return 0
  fi
  return 1
}
player_has_completed() { [[ ",$PLAYER_COMPLETED," == *",$1,"* ]]; }
player_mark_completed() {
  local id="$1"
  if ! player_has_completed "$id"; then
    PLAYER_COMPLETED="${PLAYER_COMPLETED:+$PLAYER_COMPLETED,}$id"
  fi
}
player_add_fragment()  { PLAYER_FRAGMENTS_PRESERVED=$(( PLAYER_FRAGMENTS_PRESERVED + 1 )); }
player_lose_fragment() {
  local idx="$1"
  if [[ ",$PLAYER_LOST_FRAG_INDICES," != *",$idx,"* ]]; then
    PLAYER_LOST_FRAG_INDICES="${PLAYER_LOST_FRAG_INDICES:+$PLAYER_LOST_FRAG_INDICES,}$idx"
    PLAYER_FRAGMENTS_LOST=$(( PLAYER_FRAGMENTS_LOST + 1 ))
  fi
}
player_set_decision() { DECISIONS["$1"]="$2"; }
player_get_decision() { printf '%s' "${DECISIONS[$1]:-}"; }
