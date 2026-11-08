# Fast-forward BIOS boot
set throttle off

set log_file [open [file normalize "scratch/ramp_dir0_trace.txt"] "w"]

proc sample_pos {label} {
    global log_file
    set x [debug read "VRAM" 0x1B01]
    set y [debug read "VRAM" 0x1B00]
    puts $log_file "$label: X=$x, Y=$y"
    flush $log_file
}

after realtime 1.5 {
    set throttle on
    # Press Enter to start game from Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        
        # We are in Room 20!
        after realtime 0.8 {
            sample_pos "START"
            screenshot [file normalize "scratch/ramp_dir0_00_start.png"]
            
            # Start walking LEFT towards and up the ramp (starts at 50, ramp at <=32)
            keymatrixdown 8 16
            
            # Sample every 200ms while walking up for 3.5 seconds
            for {set i 1} {$i <= 17} {incr i} {
                after realtime [expr {$i * 0.2}] "sample_pos UP_$i"
            }
            
            after realtime 3.7 {
                keymatrixup 8 16
                sample_pos "AT_TOP"
                screenshot [file normalize "scratch/ramp_dir0_01_top.png"]
                
                # Now walk RIGHT down the ramp for 3.5 seconds
                keymatrixdown 8 128
                for {set j 1} {$j <= 17} {incr j} {
                    after realtime [expr {$j * 0.2}] "sample_pos DOWN_$j"
                }
                
                after realtime 3.7 {
                    keymatrixup 8 128
                    sample_pos "AT_BOTTOM"
                    screenshot [file normalize "scratch/ramp_dir0_02_bottom.png"]
                    
                    close $log_file
                    exit
                }
            }
        }
    }
}
