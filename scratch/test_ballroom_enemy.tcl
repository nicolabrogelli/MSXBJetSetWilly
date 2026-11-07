after realtime 6.5 {
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            set fp [open [file normalize "scratch/ballroom_test_output.txt"] w]
            set r0 [debug read memory 0xC026]
            puts $fp "GAME STARTED: room=$r0"
            flush $fp

            # Set current_room to 19 and press Q to warp to Room 20 (BallRoomWest)
            # Warp logic: Q warps to (current_room + 1)
            debug write memory 0xC026 19
            keymatrixdown 4 64
            after realtime 0.3 {
                keymatrixup 4 64
                after realtime 0.8 {
                    set r_ball [debug read memory 0xC026]
                    puts $fp "WARPED TO ROOM: room=$r_ball"
                    flush $fp

                    # Place Willy in a safe spot on the floor so he doesn't die or collect items
                    debug write memory 0xC000 20
                    debug write memory 0xC001 104

                    # Let's inspect items_grid and room_cell_colors for the items at Row 12
                    # Cols: 17, 18, 20, 22, 23, 25, 27
                    set cols {17 18 20 22 23 25 27}
                    set expected_colors {}
                    foreach c $cols {
                        set idx [expr {12 * 32 + $c}]
                        set grid_val [debug read memory [expr {0xC372 + $idx}]]
                        set cell_col [debug read memory [expr {0xC572 + $idx}]]
                        set vram_addr [expr {0x2000 + $idx * 8}]
                        set vram_col [debug read "VRAM" $vram_addr]
                        lappend expected_colors $cell_col
                        puts $fp "INIT ITEM Col=$c: items_grid=$grid_val, room_cell_colors=[format 0x%02X $cell_col], VRAM_PCT=[format 0x%02X $vram_col]"
                    }
                    flush $fp

                    # Now monitor for 120 frames (~4 seconds) while the Kangaroo moves across the items
                    set step 0
                    set kangaroo_slot_x [expr {0xC052 + 2}] ;# ActiveEnemies[0].CurrentX
                    set kangaroo_slot_y [expr {0xC052 + 3}] ;# ActiveEnemies[0].CurrentY
                    set color_mismatch 0

                    proc check_step {fp cols expected_colors} {
                        global step color_mismatch
                        incr step

                        # Read Kangaroo position
                        set kx [debug read memory 0xC11C]
                        set ky [debug read memory 0xC11D]

                        # Check each item cell's VRAM PCT
                        set mismatches_in_step 0
                        for {set i 0} {$i < [llength $cols]} {incr i} {
                            set c [lindex $cols $i]
                            set exp_c [lindex $expected_colors $i]
                            set idx [expr {12 * 32 + $c}]
                            set vram_addr [expr {0x2000 + $idx * 8}]
                            set cur_vram [debug read "VRAM" $vram_addr]
                            set cur_cache [debug read memory [expr {0xC572 + $idx}]]

                            if {$cur_vram != $exp_c} {
                                puts $fp "MISMATCH at step $step (Kangaroo at X=$kx, Y=$ky): Col $c VRAM=[format 0x%02X $cur_vram] expected=[format 0x%02X $exp_c]"
                                incr color_mismatch
                                incr mismatches_in_step
                            }
                            if {$cur_cache != $exp_c} {
                                puts $fp "CACHE MISMATCH at step $step: Col $c Cache=[format 0x%02X $cur_cache] expected=[format 0x%02X $exp_c]"
                                incr color_mismatch
                            }
                        }

                        if {$step % 15 == 0} {
                            puts $fp "STEP $step: Kangaroo X=$kx, Y=$ky | VRAM mismatches: $color_mismatch"
                            flush $fp
                        }

                        if {$step < 120} {
                            after realtime 0.035 [list check_step $fp $cols $expected_colors]
                        } else {
                            puts $fp "COMPLETED 120 STEPS. Total mismatches: $color_mismatch"
                            close $fp
                            screenshot [file normalize "scratch/ballroom_kangaroo_test.png"]
                            quit
                        }
                    }

                    after realtime 0.05 [list check_step $fp $cols $expected_colors]
                }
            }
        }
    }
}
