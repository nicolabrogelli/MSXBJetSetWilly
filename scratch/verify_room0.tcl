# verify_room0.tcl
catch {set throttle off}

after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/room0_log.txt"] w]
            puts $f "=== JET SET WILLY - ROOM 0 (THE OFF LICENCE) VERIFICATION ==="
            
            # Enemy 1 (Radar): GREEN (4) -> MSX 3
            set e1col [expr {[debug read "VRAM" 0x1B07] & 0x0F}]
            # Enemy 2 (Faccia): RED (2) -> MSX 8
            set e2col [expr {[debug read "VRAM" 0x1B0B] & 0x0F}]
            # Enemy 3 (Palla): CYAN (5) -> MSX 7
            set e3col [expr {[debug read "VRAM" 0x1B0F] & 0x0F}]
            puts $f [format "Enemies: Radar=%d (exp 3), Faccia=%d (exp 8), Palla=%d (exp 7)" $e1col $e2col $e3col]
            
            # Check 12 items on row 4 (cols 19..30)
            puts $f "--- 12 ITEMS ON ROW 4 ---"
            # Row 4 is in Bank 0 (PCT starts at 0x2000, PNT at 0x1800)
            for {set c 19} {$c <= 30} {incr c} {
                set tile [debug read "VRAM" [expr {0x1800 + 4 * 32 + $c}]]
                set col_byte [debug read "VRAM" [expr {0x2000 + $tile * 8}]]
                set ink [expr {($col_byte >> 4) & 0x0F}]
                set pap [expr {$col_byte & 0x0F}]
                puts $f [format "Col %2d: Tile=%2d ColorByte=0x%02X Ink=%2d Pap=%2d" $c $tile $col_byte $ink $pap]
            }
            
            screenshot [file normalize "scratch/off_licence_verified.png"]
            close $f
            exit
        }
    }
}
