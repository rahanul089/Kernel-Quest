#!/usr/bin/env bash
# config.sh — constants, theme, layout.

KQ_VERSION="2.0"
PERFECT_SCORE=900
START_HP=100
START_ENERGY=100
INVALID_HP_COST=5
INVALID_HP_MAX=3
RETRY_ENERGY_COST=5
BOSS_ROUNDS=4
BOSS_RANK_HP_COST=5
TIER_EASY_MULT=1.0
TIER_MEDIUM_MULT=1.5
TIER_HARD_MULT=2.0

DATA_DIR="data"
SAVE_FILE="$DATA_DIR/savegame.txt"
DEC_FILE="$DATA_DIR/decisions.txt"
ACH_FILE="$DATA_DIR/achievements.txt"
FRAG_FILE="$DATA_DIR/fragments.txt"

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 \
   && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  C_RESET="$(tput sgr0)"; C_BOLD="$(tput bold)"; C_DIM="$(tput dim 2>/dev/null || true)"
  C_UNDER="$(tput smul 2>/dev/null || true)"
  C_RED="$(tput setaf 1)"; C_GREEN="$(tput setaf 2)"; C_YELLOW="$(tput setaf 3)"
  C_BLUE="$(tput setaf 4)"; C_MAGENTA="$(tput setaf 5)"; C_CYAN="$(tput setaf 6)"
  C_WHITE="$(tput setaf 7)"; C_BLACK="$(tput setaf 0)"
else
  C_RESET=""; C_BOLD=""; C_DIM=""; C_UNDER=""
  C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_MAGENTA=""; C_CYAN=""; C_WHITE=""; C_BLACK=""
fi
C_OK="$C_GREEN"; C_DANGER="$C_RED"; C_WARN="$C_YELLOW"
C_INFO="$C_CYAN"; C_SPECIAL="$C_MAGENTA"; C_MUTED="$C_DIM"

BOX_H="─"; BOX_V="│"
BOX_TL="┌"; BOX_TR="┐"; BOX_BL="└"; BOX_BR="┘"

ICON_OK="[+]"; ICON_FAIL="[x]"; ICON_WARN="[!]"; ICON_INFO="[i]"
ICON_HEART="HP"; ICON_BOLT="EN"

TERM_COLS=80
TERM_ROWS=24
