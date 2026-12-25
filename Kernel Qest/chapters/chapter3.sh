#!/usr/bin/env bash
# chapter3.sh — MFT vs MVT.

chapter3_main() {
  chapter_intro 3
  clear; draw_chrome; goto 4 1
  center "$C_BOLD  CHAPTER 3: THE PARTITION PROTOCOL  $C_RESET"
  printf '\n'
  printf '%sMFT scenario:%s partitions 200 200 200 200; processes 150,200,100,250\n' "$C_BOLD" "$C_RESET"
  printf '%sMVT scenario:%s single pool 800; allocate/release sequence\n\n' "$C_BOLD" "$C_RESET"
  menu_select "Choose a path" \
    "MFT — stability (later chapters easier, lower ceiling)" \
    "MVT — fluidity (later chapters harder, higher ceiling)"
  case "$MENU_RESULT" in
    0) CH3_CHOICE="mft" ;; 1) CH3_CHOICE="mvt" ;; *) CH3_CHOICE="mft" ;;
  esac

  BLOCK_SIZE=(200 200 200 200)
  PROC_SIZE=(); PROC_SIZE[1]=150; PROC_SIZE[2]=200; PROC_SIZE[3]=100; PROC_SIZE[4]=250
  PID=(1 2 3 4)
  mft_run
  local mft_frag="$INT_FRAG_TOTAL" mft_rej="$UNALLOCATED_COUNT"

  mvt_init 800; ALLOC_BLOCK=()
  mvt_alloc 1 150; mvt_alloc 2 200; mvt_alloc 3 100; mvt_alloc 4 250
  local mvt_free; mvt_free="$(mvt_free_total)"
  local mvt_regions; mvt_regions="$(mvt_free_region_count)"
  local mvt_largest; mvt_largest="$(mvt_largest_free)"

  clear; draw_chrome; goto 4 1
  printf '%sMFT result:%s internal frag=%s rejected=%s\n' "$C_BOLD" "$C_RESET" "$mft_frag" "$mft_rej"
  printf '%sMVT result:%s free=%s regions=%s largest=%s\n\n' "$C_BOLD" "$C_RESET" "$mvt_free" "$mvt_regions" "$mvt_largest"

  local total_alloc=700
  local score=100
  if [[ "$CH3_CHOICE" == "mft" ]]; then
    (( mft_frag >= 0 )) && score=$((score+30))
  else
    (( mvt_free == 800 - total_alloc )) && score=$((score+30))
  fi
  local total_waste
  if [[ "$CH3_CHOICE" == "mft" ]]; then total_waste="$mft_frag"
  else total_waste=$(( mvt_free - mvt_largest )); fi
  (( total_waste >= 0 )) && score=$((score+20))
  printf '%sScore: %d%s\n' "$C_GREEN" "$score" "$C_RESET"
  player_add_score "$score"
  player_set_decision ch3_choice "$CH3_CHOICE"
  player_mark_completed "part_${CH3_CHOICE}"
  if [[ "$PLAYER_COMPLETED" == *part_mft* && "$PLAYER_COMPLETED" == *part_mvt* ]]; then
    player_unlock_achievement "partition_expert"
  fi
  save_game
  chapter_outro 3
  PLAYER_CHAPTER=4; save_game
  router_pop
}
