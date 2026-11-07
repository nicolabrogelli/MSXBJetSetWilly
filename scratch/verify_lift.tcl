# Verify Lift in Room 32 (The Bathroom)
set f [open [file normalize "scratch/lift_log.txt"] w]
puts $f "=== LIFT VERIFICATION IN ROOM 32 ==="

after realtime 4.0 {
    keymatrixdown 8 1 ;# Space
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 8 1
    keymatrixup 7 128
}

after realtime 8.0 {
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        # Read Willy (Sprite 0)
        set wy [debug read "VRAM" 0x1B00]
        set wx [debug read "VRAM" 0x1B01]
        set wpat [expr {[debug read "VRAM" 0x1B02] / 4}]
        
        # Read Lift Sprite 9
        set s9_addr [expr {0x1B00 + 9 * 4}]
        set s9_y [debug read "VRAM" [expr {$s9_addr + 0}]]
        set s9_x [debug read "VRAM" [expr {$s9_addr + 1}]]
        set s9_pat [expr {[debug read "VRAM" [expr {$s9_addr + 2}]] / 4}]
        set s9_col [expr {[debug read "VRAM" [expr {$s9_addr + 3}]] & 15}]

        # Read Lift Sprite 10
        set s10_addr [expr {0x1B00 + 10 * 4}]
        set s10_y [debug read "VRAM" [expr {$s10_addr + 0}]]
        set s10_x [debug read "VRAM" [expr {$s10_addr + 1}]]
        set s10_pat [expr {[debug read "VRAM" [expr {$s10_addr + 2}]] / 4}]
        set s10_col [expr {[debug read "VRAM" [expr {$s10_addr + 3}]] & 15}]

        puts $f [format "Frame %2d: Willy=(%3d,%3d) Lift_S9=(X=%3d,Y=%3d,pat=%2d,col=%2d) Lift_S10=(X=%3d,Y=%3d,pat=%2d,col=%2d)" $sample_count $wx $wy $s9_x $s9_y $s9_pat $s9_col $s10_x $s10_y $s10_pat $s10_col]
        
        incr sample_count
        if {$sample_count < 30} {
            after realtime 0.05 [list sample_loop $f]
        } else {
            # Dump VRAM pattern 56 and 57
            puts $f "=== PATTERN 56 BYTES (VRAM 16128) ==="
            set pat56_bytes {}
            for {set i 0} {$i < 32} {incr i} {
                lappend pat56_bytes [format "%02X" [debug read "VRAM" [expr {16128 + $i}]]]
            }
            puts $f [join $pat56_bytes " "]

            puts $f "=== PATTERN 57 BYTES (VRAM 16160) ==="
            set pat57_bytes {}
            for {set i 0} {$i < 32} {incr i} {
                lappend pat57_bytes [format "%02X" [debug read "VRAM" [expr {16160 + $i}]]]
            }
            puts $f [join $pat57_bytes " "]

            screenshot [file normalize "scratch/verify_lift.png"]
            close $f
            quit
        }
    }
    sample_loop $f
}
