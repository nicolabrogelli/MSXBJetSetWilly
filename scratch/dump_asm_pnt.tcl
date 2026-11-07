after realtime 5.0 {
    keymatrixdown 8 1
    after realtime 0.3 {
        keymatrixup 8 1
        after realtime 2.0 {
            set f [open [file normalize "scratch/asm_pnt_dump.txt"] w]
            puts $f "=== ASM NAME TABLE BANK 2 (0x1A00..0x1AFF) ==="
            for {set r 16} {$r < 24} {incr r} {
                set hex_str ""
                for {set c 0} {$c < 32} {incr c} {
                    set ch [debug read "VRAM" [expr {0x1800 + $r * 32 + $c}]]
                    append hex_str [format "%02X " $ch]
                }
                puts $f [format "Row %2d: %s" $r $hex_str]
            }
            close $f
            quit
        }
    }
}
