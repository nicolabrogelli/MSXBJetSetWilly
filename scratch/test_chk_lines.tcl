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
            
            set f [open [file normalize "scratch/trace_chk_lines.txt"] w]
            fconfigure $f -buffering line
            
            debug set_bp 0x8f57 {} { global f; puts $f "Line 150: it(i) = 1" }
            debug set_bp 0x8f72 {} { global f; puts $f "Line 151: gs(gITM) - 1" }
            debug set_bp 0x8fa2 {} { global f; puts $f "Line 152: VPOKE 6144" }
            debug set_bp 0x8fc4 {} { global f; puts $f "Line 153: POKE mb" }
            debug set_bp 0x8fe8 {} { global f; puts $f "Line 154a: SOUND 0, 50" }
            debug set_bp 0x8ff7 {} { global f; puts $f "Line 154b: SOUND 1, 0" }
            debug set_bp 0x9006 {} { global f; puts $f "Line 154c: SOUND 8, 15" }
            debug set_bp 0x9015 {} { global f; puts $f "Line 155: CALL draw_hud" }
            debug set_bp 0x9018 {} { global f; puts $f "Line 159: NEXT i" }
            debug set_bp 0x902c {} { global f; puts $f "Line 160: END SUB" }
            
            after realtime 0.5 {
                close $f
                exit
            }
        }
    }
}
