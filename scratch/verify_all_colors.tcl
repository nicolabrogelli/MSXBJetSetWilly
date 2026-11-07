# verify_all_colors.tcl
catch {set throttle off}

# At 1.5s (with throttle off, plenty of MSX frames have passed):
after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/all_colors_log.txt"] w]
            puts $f "=== JET SET WILLY - VRAM SPRITE AND ITEM COLOR VERIFICATION ==="
            
            # 1. Willy (Sprite 0 at 0x1B00)
            set wy [debug read "VRAM" 0x1B00]
            set wx [debug read "VRAM" 0x1B01]
            set wpat [debug read "VRAM" 0x1B02]
            set wcol [expr {[debug read "VRAM" 0x1B03] & 0x0F}]
            puts $f [format "Willy (Sprite 0): Pos=(%d,%d), Pat=%d, MSX Color=%d (Expected 15 = White)" $wx $wy $wpat $wcol]
            
            # 2. Enemy 1 in The Bathroom (Fantasma, Sprite 1 at 0x1B04)
            # TheBathroomReserved: DEFB 4 (Green), WHITE (7), YELLOW (6), CYAN (5)
            # Spectrum 4 (Green) -> MSX Color 3 (Light Green)
            set e1y [debug read "VRAM" 0x1B04]
            set e1x [debug read "VRAM" 0x1B05]
            set e1pat [debug read "VRAM" 0x1B06]
            set e1col [expr {[debug read "VRAM" 0x1B07] & 0x0F}]
            puts $f [format "Enemy 1 (Fantasma, Sprite 1): Pos=(%d,%d), Pat=%d, MSX Color=%d (Expected 3 = Light Green)" $e1x $e1y $e1pat $e1col]
            
            # 3. Enemy 2 in The Bathroom (WC, Sprite 2 at 0x1B08)
            # Spectrum 7 (White) -> MSX Color 15 (White)
            set e2y [debug read "VRAM" 0x1B08]
            set e2x [debug read "VRAM" 0x1B09]
            set e2pat [debug read "VRAM" 0x1B0A]
            set e2col [expr {[debug read "VRAM" 0x1B0B] & 0x0F}]
            puts $f [format "Enemy 2 (WC, Sprite 2): Pos=(%d,%d), Pat=%d, MSX Color=%d (Expected 15 = White)" $e2x $e2y $e2pat $e2col]
            
            # 4. Item in The Bathroom: (Col 23, Row 13)
            # Name Table at 0x1800 + 13 * 32 + 23 = 0x19B7
            set item_tile [debug read "VRAM" [expr {0x1800 + 13 * 32 + 23}]]
            puts $f [format "Bathroom Item (Col 23, Row 13): Tile Code = %d" $item_tile]
            
            # Row 13 is in Bank 1 (Rows 8..15)
            # Bank 1 Pattern Color Table (PCT) is at 0x2800
            set item_color_byte [debug read "VRAM" [expr {0x2800 + $item_tile * 8}]]
            set item_ink [expr {($item_color_byte >> 4) & 0x0F}]
            set item_pap [expr {$item_color_byte & 0x0F}]
            puts $f [format "Bathroom Item Tile %d PCT Color: Byte=0x%02X, Ink=%d, Paper=%d (Expected Ink=7 Cyan, Paper=1 Black, Byte=0x71/113)" $item_tile $item_color_byte $item_ink $item_pap]
            
            screenshot [file normalize "scratch/bathroom_colors_verified.png"]
            puts $f "SUCCESS: Screenshot saved to scratch/bathroom_colors_verified.png"
            close $f
            exit
        }
    }
}
