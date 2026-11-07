# Test jump left over bathtub in Room 32
set f [open [file normalize "scratch/jump_bath_log.txt"] w]
puts $f "=== JUMP OVER BATHTUB TEST ==="

after realtime 4.0 {
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 7 128
}

# Start walking left at 7.5s
after realtime 7.5 {
    keymatrixdown 8 16 ;# Left arrow
}

# Jump left at 8.0s
after realtime 8.0 {
    keymatrixdown 8 1 ;# Space
}
after realtime 8.3 {
    keymatrixup 8 1 ;# Space released
}

# Jump again at 9.0s to clear the other side
after realtime 9.0 {
    keymatrixdown 8 1 ;# Space
}
after realtime 9.3 {
    keymatrixup 8 1
}

# Jump again at 10.5s to clear elevator if needed
after realtime 10.5 {
    keymatrixdown 8 1 ;# Space
}
after realtime 10.8 {
    keymatrixup 8 1
}

after realtime 13.0 {
    keymatrixup 8 16 ;# Left arrow released
}

after realtime 7.8 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [expr {[debug read "VRAM" 0x1B02] / 4}]

        puts $f [format "T=%5.2f Willy=(%3d,%3d,pat=%2d)" [expr {$sample_count * 0.1}] $wx $wy $wpat]
        
        incr sample_count
        if {$sample_count < 70} {
            after realtime 0.1 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_jump_bath.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
