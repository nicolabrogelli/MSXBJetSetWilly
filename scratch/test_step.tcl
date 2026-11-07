set throttle off
after realtime 1.5 {
    keymatrixdown 7 128 ;# Enter
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Place Willy at (192, 104)
            debug write memory 0xc320 192
            debug write memory 0xc321 0
            debug write memory 0xc322 104
            debug write memory 0xc323 0
            
            # Press Left Arrow
            keymatrixdown 8 16
            
            set f [open [file normalize "scratch/trace_step_by_step.txt"] w]
            fconfigure $f -buffering line
            
            debug set_bp 0x74be {} { global f; puts $f "Entering chk_items" }
            debug set_bp 0x74c3 {} { global f; puts $f "Returned from chk_items -> Entering upd_clock" }
            debug set_bp 0x74c8 {} { global f; puts $f "Returned from upd_clock -> Entering chkhits" }
            debug set_bp 0x7968 {} { global f; puts $f "Reached GOTO game_loop" }
            
            after realtime 0.5 {
                close $f
                exit
            }
        }
    }
}
