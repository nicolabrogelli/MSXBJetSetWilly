proc press_a {count callback} {
    if {$count <= 0} {
        eval $callback
        return
    }
    keymatrixdown 2 64
    after realtime 0.15 [list release_a $count $callback]
}

proc release_a {count callback} {
    keymatrixup 2 64
    after realtime 0.25 [list press_a [expr {$count - 1}] $callback]
}

after realtime 6.5 {
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Now in The Bathroom (32). Press 'A' 20 times to reach room 12 (OutALimb)
            press_a 20 {
                set r [debug read memory 0xC026]
                set b [debug read memory 0xC871]
                set rptr_l [debug read memory 0xC030]
                set rptr_h [debug read memory 0xC031]
                set rptr [expr {$rptr_l | ($rptr_h << 8)}]
                
                set f [open [file normalize "scratch/death_test_log.txt"] w]
                puts $f [format "REACHED ROOM: current_room=%d, bank=%d, room_ptr=0x%04X" $r $b $rptr]
                flush $f
                screenshot [file normalize "scratch/room12_before_death.png"]
                
                # Now trigger WillyDies by setting PC to WillyDies (0x6274)
                debug set_register PC 0x6274
                
                # Wait 2 seconds for death animation and respawn (normal_respawn is 25 frames = 0.5s)
                after realtime 2.0 {
                    set r_after [debug read memory 0xC026]
                    set b_after [debug read memory 0xC871]
                    set rptr_l [debug read memory 0xC030]
                    set rptr_h [debug read memory 0xC031]
                    set rptr_after [expr {$rptr_l | ($rptr_h << 8)}]
                    
                    puts $f [format "AFTER RESPAWN: current_room=%d, bank=%d, room_ptr=0x%04X" $r_after $b_after $rptr_after]
                    close $f
                    
                    screenshot [file normalize "scratch/room_after_death.png"]
                    quit
                }
            }
        }
    }
}
