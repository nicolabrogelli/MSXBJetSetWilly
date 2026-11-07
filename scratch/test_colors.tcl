# test_colors.tcl
after realtime 3.0 {
    # Press Enter to start game
    keymatrixdown 7 128
}
after realtime 4.5 {
    keymatrixup 7 128
}

after realtime 6.0 {
    set f [open [file normalize "scratch/color_check.txt"] w]
    puts $f "=== VRAM COLOR CHECK IN STARTING ROOM (THE BATHROOM) ==="
    
    # Check Willy (Sprite 0)
    set wy [debug read "VRAM" 0x1B00]
    set wx [debug read "VRAM" 0x1B01]
    set wpat [debug read "VRAM" 0x1B02]
    set wcol [debug read "VRAM" 0x1B03]
    puts $f [format "Willy: Sprite 0 pos=(%d,%d) pat=%d col=%d (expected col=15)" $wx $wy $wpat $wcol]
    
    # Check Enemy 1 (Fantasma)
    set e1y [debug read "VRAM" [expr {0x1B00 + 4}]]
    set e1x [debug read "VRAM" [expr {0x1B01 + 4}]]
    set e1pat [debug read "VRAM" [expr {0x1B02 + 4}]]
    set e1col [debug read "VRAM" [expr {0x1B03 + 4}]]
    puts $f [format "Enemy 1 (Fantasma): Sprite 1 pos=(%d,%d) pat=%d col=%d (expected col=3 Light Green)" $e1x $e1y $e1pat $e1col]
    
    # Check Enemy 2 (WC)
    set e2y [debug read "VRAM" [expr {0x1B00 + 8}]]
    set e2x [debug read "VRAM" [expr {0x1B01 + 8}]]
    set e2pat [debug read "VRAM" [expr {0x1B02 + 8}]]
    set e2col [debug read "VRAM" [expr {0x1B03 + 8}]]
    puts $f [format "Enemy 2 (WC): Sprite 2 pos=(%d,%d) pat=%d col=%d (expected col=15 White)" $e2x $e2y $e2pat $e2col]
    
    # Check Item in The Bathroom: (col 23, row 13)
    # Name Table address: 0x1800 + 13 * 32 + 23 = 0x1800 + 439 = 0x19B7
    set tile [debug read "VRAM" [expr {0x1800 + 13 * 32 + 23}]]
    puts $f [format "Bathroom Item Cell (col 23, row 13): tile=%d" $tile]
    
    # Read color of this tile in Bank 1 (row 13 is in bank 1, PCT starts at 0x2800)
    set tile_col [debug read "VRAM" [expr {0x2800 + $tile * 8}]]
    puts $f [format "Bathroom Item Tile %d PCT color: 0x%02X (%d) (expected 0x71 = 113, Cyan on Black)" $tile $tile_col $tile_col]
    
    screenshot [file normalize "scratch/bathroom_colors.png"]
    close $f
    quit
}
