# Test pit fall from Room 33 to Room 27 and verify respawn at (168, 4)
set f [open [file normalize "scratch/fall_respawn_log.txt"] w]
puts $f "=== PIT FALL AND RESPAWN IN ROOM 27 ==="

after realtime 4.0 {
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 7 128
}

# Walk left at 7.5s towards the pit at X=168
after realtime 7.5 {
    keymatrixdown 8 16 ;# Left arrow
}

# Release left at 9.5s (after falling into Room 27)
after realtime 9.5 {
    keymatrixup 8 16
}

after realtime 7.8 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [expr {[debug read "VRAM" 0x1B02] / 4}]

        # Read room name first char from VRAM (4096 = Row 16, Col 0)
        # Room 33 = "Top Landing" (T = 84)
        # Room 27 = "First Landing" (F = 70)
        set rch [debug read "VRAM" 4096]

        puts $f [format "T=%5.2f Willy=(%3d,%3d,pat=%2d)" [expr {$sample_count * 0.1}] $wx $wy $wpat]
        
        incr sample_count
        if {$sample_count < 70} {
            after realtime 0.1 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_fall_respawn.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
