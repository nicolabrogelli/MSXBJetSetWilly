after realtime 6.5 {
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # In Bathroom (32). Let's warp directly to OutALimb (12) by setting current_room=12
            # and calling LoadRoomAndRestart via PC=0x51E2 (LoadRoomAndRestart address)
            # Or even better: let's write memory 0xC026 (current_room) = 12,
            # and trigger room change by pressing 'Q' once after setting current_room=11!
            # If current_room=11, pressing Q will do inc a -> 12, select bank, load room 12!
            debug write memory 0xC026 11
            after realtime 0.2 {
                # Press Q (Row 4, Bit 6)
                keymatrixdown 4 64
                after realtime 0.3 {
                    keymatrixup 4 64
                    after realtime 1.5 {
                        set r [debug read memory 0xC026]
                        set b [debug read memory 0xC871]
                        set rptr_l [debug read memory 0xC030]
                        set rptr_h [debug read memory 0xC031]
                        set rptr [expr {$rptr_l | ($rptr_h << 8)}]
                        
                        set f [open [file normalize "scratch/verify_death_log.txt"] w]
                        puts $f [format "ENTERED ROOM: current_room=%d, bank=%d, room_ptr=0x%04X" $r $b $rptr]
                        flush $f
                        screenshot [file normalize "scratch/outalimb_entered.png"]
                        
                        # Now walk Willy left to fall and die (Row 4, Bit 4 = O)
                        keymatrixdown 4 16
                        after realtime 2.0 {
                            keymatrixup 4 16
                            # Wait for death animation & respawn to finish
                            after realtime 2.0 {
                                set r_after [debug read memory 0xC026]
                                set b_after [debug read memory 0xC871]
                                set rptr_l [debug read memory 0xC030]
                                set rptr_h [debug read memory 0xC031]
                                set rptr_after [expr {$rptr_l | ($rptr_h << 8)}]
                                
                                puts $f [format "AFTER DEATH & RESPAWN: current_room=%d, bank=%d, room_ptr=0x%04X" $r_after $b_after $rptr_after]
                                close $f
                                
                                screenshot [file normalize "scratch/outalimb_respawned.png"]
                                quit
                            }
                        }
                    }
                }
            }
        }
    }
}
