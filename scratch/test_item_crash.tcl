# test_item_crash.tcl
catch {set throttle off}

after realtime 1.5 {
    keymatrixdown 7 128 ;# Enter
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Start walking left towards the item (X=200 -> X=184)
            keymatrixdown 8 16 ;# Left arrow
            
            # Sample every 0.1s
            set sample_count 0
            set f [open [file normalize "scratch/crash_log.txt"] w]
            proc sample_walk {f} {
                global sample_count
                set wx [debug read "VRAM" 0x1B01]
                set wy [debug read "VRAM" 0x1B00]
                set pc [reg PC]
                set sp [reg SP]
                puts $f [format "Step %2d: Willy=(%3d,%3d), PC=0x%04X, SP=0x%04X" $sample_count $wx $wy $pc $sp]
                flush $f
                incr sample_count
                if {$sample_count < 50} {
                    after realtime 0.05 [list sample_walk $f]
                } else {
                    screenshot [file normalize "scratch/crash_screenshot.png"]
                    close $f
                    exit
                }
            }
            sample_walk $f
        }
    }
}
