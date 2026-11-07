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
            
            set f [open [file normalize "scratch/trace_all_calls.txt"] w]
            fconfigure $f -buffering line
            
            set fnum 0
            debug set_bp 0x7460 {} { global f fnum; incr fnum; puts $f "=== FRAME $fnum ===" }
            debug set_bp 0x74aa {} { global f; puts $f "  CALL walk" }
            debug set_bp 0x74af {} { global f; puts $f "  CALL phys" }
            debug set_bp 0x74b4 {} { global f; puts $f "  CALL enem" }
            debug set_bp 0x74b9 {} { global f; puts $f "  CALL lifts" }
            debug set_bp 0x74be {} { global f; puts $f "  CALL chk_items" }
            debug set_bp 0x74c3 {} { global f; puts $f "  CALL upd_clock" }
            debug set_bp 0x74c8 {} { global f; puts $f "  CALL chkhits" }
            debug set_bp 0x74cd {} { global f; puts $f "  check DIE" }
            debug set_bp 0x74ef {} { global f; puts $f "  CALL willy_die" }
            debug set_bp 0x7519 {} { global f; puts $f "  PUT SPRITE Willy" }
            debug set_bp 0x7968 {} { global f; puts $f "  GOTO game_loop" }
            
            after realtime 0.5 {
                close $f
                exit
            }
        }
    }
}
