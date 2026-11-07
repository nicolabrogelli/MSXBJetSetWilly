set throttle off
after realtime 1.5 {
    keymatrixdown 7 128 ;# Enter
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/test_pickup_basic.txt"] w]
            puts $f "Starting teleport test..."
            # Check item 45 flag before: it(45) at 0xc7e4 + 45*2 = 0xc7e4 + 90 = 0xc83e
            set it45_before [debug read "Memory" [expr {0xc7e4 + 45*2}]]
            set itm_before [debug read "Memory" [expr {0xc2c0 + 30*2}]]
            puts $f "Before: it(45)=$it45_before, items_remaining=$itm_before"
            
            # Teleport Willy to (184, 104)
            debug write "Memory" 0xc320 184
            debug write "Memory" 0xc321 0
            debug write "Memory" 0xc322 104
            debug write "Memory" 0xc323 0
            
            after realtime 1.0 {
                set it45_after [debug read "Memory" [expr {0xc7e4 + 45*2}]]
                set itm_after [debug read "Memory" [expr {0xc2c0 + 30*2}]]
                set pc [reg PC]
                set sp [reg SP]
                puts $f "After 1.0s: it(45)=$it45_after, items_remaining=$itm_after, PC=[format 0x%04X $pc], SP=[format 0x%04X $sp]"
                
                # Check 0.5s later to see if PC is changing (not frozen)
                after realtime 0.5 {
                    set pc2 [reg PC]
                    puts $f "After 1.5s: PC=[format 0x%04X $pc2]"
                    screenshot [file normalize "scratch/test_pickup_basic.png"]
                    close $f
                    exit
                }
            }
        }
    }
}
