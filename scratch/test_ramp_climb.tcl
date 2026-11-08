# Fast-forward BIOS boot
set throttle off

set log_file [open [file normalize "scratch/ramp_trace.txt"] "w"]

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
        
        # We are in Room 0!
        after realtime 0.8 {
            sample_pos "START"
            screenshot [file normalize "scratch/ramp_00_start.png"]
            
            # Start walking RIGHT towards and up the ramp
            keymatrixdown 8 128
            
            # Sample every 200ms while walking up for 5.0 seconds
            for {set i 1} {$i <= 25} {incr i} {
                after realtime [expr {$i * 0.2}] "sample_pos UP_$i"
            }
            
            after realtime 5.2 {
                keymatrixup 8 128
                sample_pos "AT_TOP"
                screenshot [file normalize "scratch/ramp_01_top.png"]
                
                # Now walk LEFT down the ramp for 5.0 seconds
                keymatrixdown 8 16
                for {set j 1} {$j <= 25} {incr j} {
                    after realtime [expr {$j * 0.2}] "sample_pos DOWN_$j"
                }
                
                after realtime 5.2 {
                    keymatrixup 8 16
                    sample_pos "AT_BOTTOM"
                    screenshot [file normalize "scratch/ramp_02_bottom.png"]
                    
                    close $log_file
                    exit
                }
            }
        }
    }
}
