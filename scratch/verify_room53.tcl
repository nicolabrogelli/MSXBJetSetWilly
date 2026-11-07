# verify_room53.tcl
catch {set throttle off}

after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/room53_log.txt"] w]
            puts $f "=== JET SET WILLY - ROOM 53 (WEST BEDROOM) VERIFICATION ==="
            
            # Enemy 1 (Lametta, Sprite 1): WestBedroomReserved CYAN (5) -> MSX Color 7
            set e1col [expr {[debug read "VRAM" 0x1B07] & 0x0F}]
            set e1x [debug read "VRAM" 0x1B05]
            set e1y [debug read "VRAM" 0x1B04]
            puts $f [format "Enemy 1 (Lametta): Pos=(%d,%d) MSX Color=%d (Expected 7 = Cyan)" $e1x $e1y $e1col]
            
            # Enemy 2 (Palazzo, Sprite 2): WestBedroomReserved RED (2) -> MSX Color 8
            set e2col [expr {[debug read "VRAM" 0x1B0B] & 0x0F}]
            set e2x [debug read "VRAM" 0x1B09]
            set e2y [debug read "VRAM" 0x1B08]
            puts $f [format "Enemy 2 (Palazzo): Pos=(%d,%d) MSX Color=%d (Expected 8 = Medium Red)" $e2x $e2y $e2col]
            
            screenshot [file normalize "scratch/west_bedroom_verified.png"]
            close $f
            exit
        }
    }
}
