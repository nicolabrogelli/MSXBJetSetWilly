# Verification script for sprite animation and direction patterns
after realtime 3.5 {
    # Press Enter to start
    keymatrixdown 7 128
    after realtime 0.2 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/anim_log.txt"] w]
            puts $f "=== ENEMY ANIMATION SAMPLING ==="
            
            # Sample Sprite 1 over 40 frames
            set sample_count 0
            proc sample_enemy {f} {
                global sample_count
                set sat_addr [expr {0x1B00 + 1 * 4}]
                set y [debug read "VRAM" [expr {$sat_addr + 0}]]
                set x [debug read "VRAM" [expr {$sat_addr + 1}]]
                set pat [debug read "VRAM" [expr {$sat_addr + 2}]]
                set col [debug read "VRAM" [expr {$sat_addr + 3}]]
                puts $f [format "Frame %2d: X=%3d, Y=%3d, Pattern=%2d, Color=%2d" $sample_count $x $y $pat $col]
                incr sample_count
                if {$sample_count < 40} {
                    after realtime 0.08 [list sample_enemy $f]
                } else {
                    screenshot [file normalize "scratch/verify_gameplay.png"]
                    close $f
                    quit
                }
            }
            sample_enemy $f
        }
    }
}
