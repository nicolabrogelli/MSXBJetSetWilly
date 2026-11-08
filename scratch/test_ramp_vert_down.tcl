# Fast-forward BIOS boot
set throttle off

set log_file [open [file normalize "scratch/ramp_vert_down_trace.txt"] "w"]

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
        
        # We are in Room 42 (Conservatory Roof)!
        after realtime 0.8 {
            sample_pos "START_ROOM42"
            screenshot [file normalize "scratch/vert_00_roof.png"]
            
            # Walk LEFT down the ramp and through the bottom into Orangery
            keymatrixdown 8 16
            
            # Sample every 150ms for 4.5 seconds
            for {set i 1} {$i <= 25} {incr i} {
                after realtime [expr {$i * 0.15}] "sample_pos STEP_$i"
            }
            
            after realtime 4.0 {
                screenshot [file normalize "scratch/vert_01_orangery.png"]
            }
            
            after realtime 4.6 {
                keymatrixup 8 16
                sample_pos "FINAL_POS"
                screenshot [file normalize "scratch/vert_02_final.png"]
                
                close $log_file
                exit
            }
        }
    }
}
