# Press Space and Enter continuously from 4s to 6s to guarantee entering the game
after realtime 4.0 {
    keymatrixdown 8 1 ;# Space
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 8 1
    keymatrixup 7 128
}

after realtime 7.0 {
    set f [open [file normalize "scratch/anim_log.txt"] w]
    puts $f "=== ENEMY ANIMATION SAMPLING IN GAME ==="
    
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        # Read Sprite 1 (first enemy)
        set sat_addr [expr {0x1B00 + 1 * 4}]
        set y [debug read "VRAM" [expr {$sat_addr + 0}]]
        set x [debug read "VRAM" [expr {$sat_addr + 1}]]
        set pat [debug read "VRAM" [expr {$sat_addr + 2}]]
        set col [debug read "VRAM" [expr {$sat_addr + 3}]]
        
        # Read Willy (Sprite 0)
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [debug read "VRAM" 0x1B02]
        
        puts $f [format "Frame %2d: Willy=(%3d,%3d,pat=%2d) Enemy1=(%3d,%3d,pat=%2d,col=%2d)" $sample_count $wx $wy $wpat $x $y $pat $col]
        incr sample_count
        if {$sample_count < 60} {
            after realtime 0.05 [list sample_loop $f]
        } else {
            screenshot [file normalize "scratch/verify_gameplay.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
