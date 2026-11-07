# Verify Willy interaction with lift
set f [open [file normalize "scratch/lift_ride_log.txt"] w]
puts $f "=== WILLY RIDING LIFT VERIFICATION ==="

after realtime 4.0 {
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 7 128
}

# In-game at 7.0s: Willy walks LEFT towards the lift
after realtime 7.5 {
    keymatrixdown 8 16 ;# Left arrow
}

# Jump while moving left at 9.0s
after realtime 9.0 {
    keymatrixdown 8 1 ;# Jump
}
after realtime 9.3 {
    keymatrixup 8 1
}

after realtime 8.0 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        
        set s9_addr [expr {0x1B00 + 9 * 4}]
        set ly [debug read "VRAM" [expr {$s9_addr + 0}]]
        set lx [debug read "VRAM" [expr {$s9_addr + 1}]]

        # Read on_lift flag or check relative position
        puts $f [format "T=%4.2f Willy=(%3d,%3d) Lift=(%3d,%3d) DeltaY=%3d" [expr {$sample_count * 0.05}] $wx $wy $lx $ly [expr {$ly - $wy}]]
        
        incr sample_count
        if {$sample_count < 80} {
            after realtime 0.05 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_ride_lift.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
