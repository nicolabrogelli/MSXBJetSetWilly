proc test_q {} {
    # Start game with Enter
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Set current_room to 58 (last room)
            debug write memory 0xC026 58
            
            # Press Q (Row 4, bit 6 = 64)
            keymatrixdown 4 64
            after realtime 0.3 {
                keymatrixup 4 64
                
                # Check that we are now in room 0
                after realtime 0.5 {
                    set room [debug read memory 0xC026]
                    set x0 [debug read memory 0xC000]
                    
                    # Press P (Row 4, bit 5 = 32) to walk right towards ramp
                    keymatrixdown 4 32
                    after realtime 1.0 {
                        keymatrixup 4 32
                        set x1 [debug read memory 0xC000]
                        set fp [open [file normalize scratch/q_test_result.txt] w]
                        puts $fp "room=$room, x_initial=$x0, x_after_p=$x1"
                        close $fp
                        screenshot [file normalize scratch/offlicence_q_move.png]
                        exit
                    }
                }
            }
        }
    }
}
after realtime 6.0 test_q
