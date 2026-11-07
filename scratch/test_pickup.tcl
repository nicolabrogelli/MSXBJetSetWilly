after realtime 6.5 {
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            set fp [open [file normalize "scratch/pickup_test_output.txt"] w]
            # Warp to Room 20 (BallRoomWest)
            debug write memory 0xC026 19
            keymatrixdown 4 64
            after realtime 0.3 {
                keymatrixup 4 64
                after realtime 0.8 {
                    set items_before [debug read memory 0xC017]
                    puts $fp "ITEMS COLLECTED BEFORE: $items_before"

                    # Teleport Willy directly onto the item at Col 17, Row 12 (X=136, Y=96)
                    debug write memory 0xC000 136
                    debug write memory 0xC001 96

                    after realtime 0.5 {
                        set items_after [debug read memory 0xC017]
                        set idx [expr {12 * 32 + 17}]
                        set grid_after [debug read memory [expr {0xC372 + $idx}]]
                        set cell_col_after [debug read memory [expr {0xC572 + $idx}]]
                        set vram_addr [expr {0x2000 + $idx * 8}]
                        set vram_col_after [debug read "VRAM" $vram_addr]

                        puts $fp "ITEMS COLLECTED AFTER: $items_after"
                        puts $fp "ITEM GRID: $grid_after"
                        puts $fp "ROOM CELL COLOR: [format 0x%02X $cell_col_after]"
                        puts $fp "VRAM PCT: [format 0x%02X $vram_col_after]"
                        close $fp
                        screenshot [file normalize "scratch/pickup_test.png"]
                        quit
                    }
                }
            }
        }
    }
}
