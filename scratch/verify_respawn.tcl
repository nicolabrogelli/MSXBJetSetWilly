# Verify Death and Respawn in Room 32
set f [open [file normalize "scratch/respawn_log.txt"] w]
puts $f "=== DEATH AND RESPAWN IN ROOM 32 ==="

after realtime 4.0 {
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 7 128
}

# At 8.0s, Willy walks RIGHT towards the toilet enemy at X=223
after realtime 8.0 {
    keymatrixdown 8 128 ;# Right arrow
}

# Stop walking right at 10.0s
after realtime 10.0 {
    keymatrixup 8 128
}

after realtime 7.5 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [expr {[debug read "VRAM" 0x1B02] / 4}]

        # Sample every 0.1s
        puts $f [format "T=%4.2f Willy=(%3d,%3d,pat=%2d)" [expr {$sample_count * 0.1}] $wx $wy $wpat]
        
        incr sample_count
        if {$sample_count < 60} {
            after realtime 0.1 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_respawn.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
