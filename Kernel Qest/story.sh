#!/usr/bin/env bash
# story.sh — prologue, chapter intros/outros, endings.

prologue() {
  clear; draw_chrome; goto 4 1
  typewriter "Year 2099. The city of Meridian runs on a single mind: NEXUS." 8
  typewriter "A cascading fault just fractured its kernel." 8
  typewriter "You are the last root-access engineer." 8
  typewriter "Enter kernel space. Repair it subsystem by subsystem." 8
  wait_enter
}

chapter_intro() {
  local ch="$1"
  clear; draw_chrome; goto 4 1
  case "$ch" in
    1) typewriter "CHAMBER OF FROZEN PROCESSES — the CPU scheduler awaits." 8 ;;
    2) typewriter "CITY OF BLOCKS — contiguous memory, fragmented by neglect." 8 ;;
    3) typewriter "PARTITION WALLS — fixed rooms or fluid halls?" 8 ;;
    4) typewriter "VAULT OF MEMORY FRAGMENTS — pages slip away." 8 ;;
    5) typewriter "SYSTEM OVERLOAD — every subsystem screams at once." 8 ;;
    6) typewriter "THE LAST EXECUTION — NEXUS's corrupted scheduler rises." 8 ;;
  esac
  wait_enter
}

chapter_outro() {
  local ch="$1"
  clear; draw_chrome; goto 4 1
  case "$ch" in
    1) typewriter "The chamber stabilizes. Processes breathe again." 8 ;;
    2) typewriter "The blocks settle. NEXUS remembers your choice." 8 ;;
    3) typewriter "The walls hold — or the halls flow." 8 ;;
    4) typewriter "Fragments preserved. Fragments lost. NEXUS counts them." 8 ;;
    5) typewriter "The overload recedes. Your triage held." 8 ;;
    6) typewriter "The corrupted scheduler falls silent." 8 ;;
  esac
  wait_enter
}

ending() {
  local e="$1"
  clear; draw_chrome; goto 4 1
  local ch1 ch3 ch4
  ch1="$(player_get_decision ch1_algorithm)"
  ch3="$(player_get_decision ch3_choice)"
  ch4="$(player_get_decision ch4_algorithm)"
  case "$e" in
    PERFECT_RESTORATION)
      center "$C_GREEN$C_BOLD  PERFECT RESTORATION  $C_RESET"
      typewriter "NEXUS: I remember you. Every fragment. Every choice." 8
      typewriter "You chose $ch1, walked the $ch3 path, and trusted $ch4." 8
      typewriter "The city wakes. Meridian breathes." 8 ;;
    PARTIAL_RESTORATION)
      center "$C_YELLOW$C_BOLD  PARTIAL RESTORATION  $C_RESET"
      typewriter "NEXUS: I remember some of you. Some fragments are gone." 8
      typewriter "You chose $ch1, walked the $ch3 path, and trusted $ch4." 8
      typewriter "The city survives — scarred, but alive." 8 ;;
    SYSTEM_FAILURE)
      center "$C_RED$C_BOLD  SYSTEM FAILURE  $C_RESET"
      typewriter "NEXUS: ...I do not remember you." 8
      typewriter "The city goes dark." 8 ;;
  esac
  printf '\n%sFragments preserved: %s   lost: %s%s\n' \
    "$C_DIM" "$PLAYER_FRAGMENTS_PRESERVED" "$PLAYER_FRAGMENTS_LOST" "$C_RESET"
  wait_enter
}
