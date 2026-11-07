set throttle off
after realtime 1.5 {
    keymatrixdown 7 128 ;# Enter
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/trace_walk_into_item.txt"] w]
            fconfigure $f -buffering line
            puts $f "Starting walk into item test"
            
            # Place Willy at (192, 104)
            debug write memory 0xc320 192
            debug write memory 0xc321 0
            debug write memory 0xc322 104
            debug write memory 0xc323 0
            
            # Press Left Arrow
            keymatrixdown 8 16
            
            set frame 0
            # Sample every frame or 0.05s
            proc sample_frame {f} {
                global frame
                set wx [debug read memory 0xc320]
                set itm [debug read memory [expr {0xc2c0 + 30*2}]]
                set it45 [debug read memory [expr {0xc7e4 + 45*2}]]
                set grnd [debug read memory 0xc326] ;# pp(pGRND)
                set dir [debug read memory 0xc324]  ;# pp(pDIR)
                set pc [reg PC]
                set sp [reg SP]
                puts $f "Frame $frame: X=$wx, itm_rem=$itm, it45=$it45, grnd=$grnd, dir=$dir, PC=[format 0x%04X $pc], SP=[format 0x%04X $sp]"
                incr frame
                if {$frame < 30} {
                    after realtime 0.05 [list sample_frame $f]
                } else {
                    screenshot [file normalize "scratch/willy_after_collect.png"]
                    close $f
                    exit
                }
            }
            sample_frame $f
        }
    }
}
