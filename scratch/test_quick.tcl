set throttle off
after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/test_res.txt"] w]
            fconfigure $f -buffering line
            puts $f "Enter pressed and room loaded"
            
            # Read Willy X, Y
            set wx [debug read memory 0xc320]
            set wy [debug read memory 0xc322]
            set itm [debug read memory [expr {0xc2c0 + 30*2}]]
            puts $f "Willy: X=$wx, Y=$wy, Items=$itm"
            
            # Teleport Willy to (184, 104) - into item
            debug write memory 0xc320 184
            debug write memory 0xc321 0
            debug write memory 0xc322 104
            debug write memory 0xc323 0
            puts $f "Teleported Willy to 184, 104"
            
            after realtime 0.5 {
                set wx2 [debug read memory 0xc320]
                set wy2 [debug read memory 0xc322]
                set itm2 [debug read memory [expr {0xc2c0 + 30*2}]]
                set it45 [debug read memory [expr {0xc7e4 + 45*2}]]
                set pc [reg PC]
                set sp [reg SP]
                puts $f "After 0.5s: Willy=($wx2,$wy2), Items=$itm2, it(45)=$it45, PC=[format 0x%04X $pc], SP=[format 0x%04X $sp]"
                
                after realtime 0.5 {
                    set pc2 [reg PC]
                    puts $f "After 1.0s: PC=[format 0x%04X $pc2]"
                    screenshot [file normalize "scratch/test_res.png"]
                    close $f
                    exit
                }
            }
        }
    }
}
