# Boot script to verify enemy sprite patterns in VRAM
after realtime 4.0 {
    # Press Enter (Row 7, Bit 7 in MSX keyboard matrix)
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 3.0 {
            screenshot [file normalize "scratch/verify_bathroom.png"]
            
            # Dump Sprite Attribute Table at 0x1B00 (6912)
            set f [open [file normalize "scratch/sat_dump.txt"] w]
            puts $f "=== SPRITE ATTRIBUTE TABLE (0x1B00) ==="
            for {set i 0} {$i < 12} {incr i} {
                set sat_addr [expr {0x1B00 + $i * 4}]
                set y [debug read "VRAM" [expr {$sat_addr + 0}]]
                set x [debug read "VRAM" [expr {$sat_addr + 1}]]
                set pat [debug read "VRAM" [expr {$sat_addr + 2}]]
                set col [debug read "VRAM" [expr {$sat_addr + 3}]]
                puts $f [format "Sprite %2d: Y=%3d, X=%3d, Pattern=%2d, Color=%2d" $i $y $x $pat $col]
            }
            close $f
            quit
        }
    }
}
