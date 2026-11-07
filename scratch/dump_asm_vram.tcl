after realtime 2.0 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/asm_vram_dump.txt"] w]
            puts $f "=== ASM VRAM ROWS 16..23 ==="
            
            # Print Name Table rows 16..23
            puts $f "--- NAME TABLE (0x1A00..0x1AFF) ---"
            for {set r 16} {$r < 24} {incr r} {
                set row_str ""
                set hex_str ""
                for {set c 0} {$c < 32} {incr c} {
                    set ch [debug read "VRAM" [expr {0x1800 + $r * 32 + $c}]]
                    append hex_str [format "%02X " $ch]
                    if {$ch >= 32 && $ch < 127} {
                        append row_str [format "%c" $ch]
                    } else {
                        append row_str "."
                    }
                }
                puts $f [format "Row %2d: %s | %s" $r $row_str $hex_str]
            }
            
            # Print Color Table rows 16..23
            puts $f "\n--- COLOR TABLE (0x3000..0x37FF) first byte per cell ---"
            for {set r 16} {$r < 24} {incr r} {
                set col_str ""
                for {set c 0} {$c < 32} {incr c} {
                    set pat_num [debug read "VRAM" [expr {0x1800 + $r * 32 + $c}]]
                    set col [debug read "VRAM" [expr {0x2000 + 4096 + $pat_num * 8}]]
                    append col_str [format "%02X " $col]
                }
                puts $f [format "Row %2d: %s" $r $col_str]
            }
            close $f
            quit
        }
    }
}
