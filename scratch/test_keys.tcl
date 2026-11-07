after realtime 3.5 {
    keymatrixdown 8 1
    after realtime 0.3 {
        keymatrixup 8 1
        after realtime 1.0 {
            # Check player_speed and PlayerPos before pressing P
            set speed [debug read "memory" 0xC034]
            set x_before [debug read "memory" 0xC000]
            set y_before [debug read "memory" 0xC001]
            set fp [open [file normalize scratch/diag_before.txt] "w"]
            puts $fp "speed=$speed, x=$x_before, y=$y_before"
            close $fp
            
            # Press P (row 4, bit 5 = 32)
            keymatrixdown 4 32
            after realtime 1.0 {
                keymatrixup 4 32
                set x_after [debug read "memory" 0xC000]
                set y_after [debug read "memory" 0xC001]
                set b_state [debug read "memory" 0xC004]
                set fp [open [file normalize scratch/diag_after.txt] "w"]
                puts $fp "x_after=$x_after, y_after=$y_after, body_state=$b_state"
                close $fp
                screenshot [file normalize scratch/after_p.png]
                exit
            }
        }
    }
}
