# Verify Room Transition and Respawn at Entry Point
set f [open [file normalize "scratch/room_respawn_log.txt"] w]
puts $f "=== ROOM TRANSITION AND RESPAWN TEST ==="

after realtime 4.0 {
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 7 128
}

# Start walking LEFT at 7.5s
after realtime 7.5 {
    keymatrixdown 8 16 ;# Left arrow
}

# Keep holding left until 14.0s
after realtime 14.0 {
    keymatrixup 8 16
}

after realtime 8.0 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [expr {[debug read "VRAM" 0x1B02] / 4}]

        # Check Room Name in VRAM (Row 16 starts at 4096)
        # Read first char of room name
        set ch0 [debug read "VRAM" 4096]

        puts $f [format "T=%5.2f Willy=(%3d,%3d,pat=%2d)" [expr {$sample_count * 0.1}] $wx $wy $wpat]
        
        incr sample_count
        if {$sample_count < 80} {
            after realtime 0.1 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_room_respawn.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
