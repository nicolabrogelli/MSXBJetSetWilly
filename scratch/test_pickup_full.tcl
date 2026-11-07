set throttle off
after realtime 1.5 {
    keymatrixdown 7 128 ;# Enter
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/verify_pickup_full.txt"] w]
            fconfigure $f -buffering line
            puts $f "Room 32 loaded."
            
            # Willy starts at X=200, Y=104
            # Walk left towards item at X=184
            keymatrixdown 8 16 ;# Left arrow
            
            after realtime 1.0 {
                keymatrixup 8 16
                set wx [debug read memory 0xc320]
                set itm_rem [debug read memory [expr {0xc2c0 + 30*2}]]
                set it45 [debug read memory [expr {0xc7e4 + 45*2}]]
                puts $f "After walk left: Willy X=$wx, Items remaining=$itm_rem, Item45=$it45"
                
                # Now jump right!
                keymatrixdown 8 128 ;# Right arrow
                keymatrixdown 8 1   ;# Space
                
                after realtime 0.5 {
                    keymatrixup 8 1
                    after realtime 0.5 {
                        keymatrixup 8 128
                        set wx2 [debug read memory 0xc320]
                        set wy2 [debug read memory 0xc322]
                        puts $f "After jump right: Willy X=$wx2, Y=$wy2"
                        screenshot [file normalize "scratch/verify_pickup_final.png"]
                        close $f
                        exit
                    }
                }
            }
        }
    }
}
