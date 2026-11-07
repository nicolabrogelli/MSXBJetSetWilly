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
            
            set f [open [file normalize "scratch/trace_walk_pc.txt"] w]
            fconfigure $f -buffering line
            
            # Breakpoint on WALK entry (0x8000 when seg=8)
            # In segment 0, CALL WALK is at 0x74aa
            debug set_bp 0x74aa {} {
                global f
                set wx [debug read memory 0xc320]
                set itm [debug read memory [expr {0xc2c0 + 30*2}]]
                puts $f "CALL WALK: X=$wx, itm=$itm"
            }
            
            # Breakpoint on Line 65: pp(pX) = nx
            debug set_bp 0x86be {} {
                global f
                set wx [debug read memory 0xc320]
                puts $f "HIT LINE 65 (pp(pX)=nx): cur_X=$wx"
            }
            
            after realtime 0.5 {
                close $f
                exit
            }
        }
    }
}
