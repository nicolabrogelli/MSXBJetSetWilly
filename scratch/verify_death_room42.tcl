after realtime 6.5 {
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Start from room 41, press Q once to reach room 42 (Conservatory Roof)
            debug write memory 0xC026 41
            after realtime 0.2 {
                # Press Q
                keymatrixdown 4 64
                after realtime 0.3 {
                    keymatrixup 4 64
                    after realtime 1.5 {
                        set r [debug read memory 0xC026]
                        set b [debug read memory 0xC871]
                        set rptr_l [debug read memory 0xC030]
                        set rptr_h [debug read memory 0xC031]
                        set rptr [expr {$rptr_l | ($rptr_h << 8)}]
                        
                        set f [open [file normalize "scratch/verify_death_room42_log.txt"] w]
                        puts $f [format "ENTERED ROOM: current_room=%d, bank=%d, room_ptr=0x%04X" $r $b $rptr]
                        flush $f
                        screenshot [file normalize "scratch/room42_entered.png"]
                        
                        # In Conservatory Roof: Willy is at X=200, Y=40. Walk left to hit guardian or fall and die
                        keymatrixdown 4 16
                        after realtime 2.0 {
                            keymatrixup 4 16
                            after realtime 2.0 {
                                set r_after [debug read memory 0xC026]
                                set b_after [debug read memory 0xC871]
                                set rptr_l [debug read memory 0xC030]
                                set rptr_h [debug read memory 0xC031]
                                set rptr_after [expr {$rptr_l | ($rptr_h << 8)}]
                                
                                puts $f [format "AFTER DEATH & RESPAWN: current_room=%d, bank=%d, room_ptr=0x%04X" $r_after $b_after $rptr_after]
                                close $f
                                
                                screenshot [file normalize "scratch/room42_respawned.png"]
                                quit
                            }
                        }
                    }
                }
            }
        }
    }
}
