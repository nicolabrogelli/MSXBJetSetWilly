after realtime 3.5 {
    # 1. Start game with Enter
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.0 {
            # In The Bathroom
            set f [open [file normalize scratch/test_results.txt] "w"]
            puts $f "=== STAGE 1: IN GAME ==="
            set r_low [debug read "memory" 0xC030]
            set r_high [debug read "memory" 0xC031]
            set r_ptr [expr {$r_low | ($r_high << 8)}]
            set lives [debug read "memory" 0xC00D]
            set items [debug read "memory" 0xC00A]
            puts $f [format "Initial room_ptr: 0x%04X, lives: %d, items: %d" $r_ptr $lives $items]

            # Simulate collecting item 45 and being in Master Bedroom (0x8ADF, room 34)
            # Valid ground position in Master Bedroom: X=200, Y=104
            debug write "memory" 0xC00A 1
            debug write "memory" 0xC84E 1
            debug write "memory" 0xC030 0xDF
            debug write "memory" 0xC031 0x8A
            debug write "memory" 0xC026 34
            # Set room_entry_positions for room 34 (0xC0A4 + 34*2 = 0xC0E8): X=200, Y=104
            debug write "memory" 0xC0E8 200
            debug write "memory" 0xC0E9 104

            # 2. Trigger Game Over (0x6200)
            debug write "memory" 0xC00D 0
            reg PC 0x6200

            # Foot animation is ~48 frames + 35 frames pause = ~83 frames = ~1.66s.
            # Wait 3.0s to ensure we are in .game_over_choice
            after realtime 3.0 {
                screenshot [file normalize scratch/game_over_screen.png]
                puts $f "=== STAGE 2: IN GAME OVER SCREEN ==="
                
                # Press 'Y' (row 5, bit 6 = 64)
                keymatrixdown 5 64
                after realtime 0.3 {
                    keymatrixup 5 64
                    after realtime 1.5 {
                        screenshot [file normalize scratch/continue_y_screen.png]
                        puts $f "=== STAGE 3: AFTER PRESSING Y ==="
                        set y_r_low [debug read "memory" 0xC030]
                        set y_r_high [debug read "memory" 0xC031]
                        set y_r_ptr [expr {$y_r_low | ($y_r_high << 8)}]
                        set y_lives [debug read "memory" 0xC00D]
                        set y_items [debug read "memory" 0xC00A]
                        set y_item45 [debug read "memory" 0xC84E]
                        set y_room [debug read "memory" 0xC026]
                        puts $f [format "room_ptr: 0x%04X, room_id: %d, lives: %d, items: %d, item45_flag: %d" $y_r_ptr $y_room $y_lives $y_items $y_item45]

                        # Now trigger Game Over again to test 'N'
                        debug write "memory" 0xC00D 0
                        reg PC 0x6200

                        after realtime 3.0 {
                            puts $f "=== STAGE 4: IN SECOND GAME OVER SCREEN ==="
                            # Press 'N' (row 4, bit 3 = 8)
                            keymatrixdown 4 8
                            after realtime 0.3 {
                                keymatrixup 4 8
                                after realtime 1.5 {
                                    screenshot [file normalize scratch/restart_n_screen.png]
                                    puts $f "=== STAGE 5: AFTER PRESSING N ==="
                                    set n_r_low [debug read "memory" 0xC030]
                                    set n_r_high [debug read "memory" 0xC031]
                                    set n_r_ptr [expr {$n_r_low | ($n_r_high << 8)}]
                                    set n_lives [debug read "memory" 0xC00D]
                                    set n_items [debug read "memory" 0xC00A]
                                    set n_item45 [debug read "memory" 0xC84E]
                                    set n_room [debug read "memory" 0xC026]
                                    puts $f [format "room_ptr: 0x%04X, room_id: %d, lives: %d, items: %d, item45_flag: %d" $n_r_ptr $n_room $n_lives $n_items $n_item45]
                                    close $f
                                    exit
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
