set throttle off
after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.0 {
            # In Bathroom. Place Willy at (186, 104) walking left
            debug write "Memory" 0xc320 186
            debug write "Memory" 0xc321 0
            debug write "Memory" 0xc322 104
            debug write "Memory" 0xc323 0
            
            # Put Left arrow down
            keymatrixdown 8 16
            
            set f [open [file normalize "scratch/trace_collide.txt"] w]
            set step 0
            
            debug set_bp 0x8d92 {} {
                global f step
                set wx [expr {[debug read "Memory" 0xc320] + [debug read "Memory" 0xc321] * 256}]
                set wy [expr {[debug read "Memory" 0xc322] + [debug read "Memory" 0xc323] * 256}]
                set itm_rem [expr {[debug read "Memory" 0xc2c0 + 30*2] + [debug read "Memory" 0xc2c1 + 30*2] * 256}]
                set b7000 [debug read "Memory" 0x8000]
                set bA000 [debug read "Memory" 0xA000]
                puts $f "Step $step: Willy=($wx,$wy), items_remaining=$itm_rem, [0x8000]=$b7000, [0xA000]=$bA000"
                flush $f
                incr step
                if {$step > 20} {
                    close $f
                    exit
                }
            }
        }
    }
}
