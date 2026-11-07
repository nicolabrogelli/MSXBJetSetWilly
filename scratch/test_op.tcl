proc run_test {} {
    # Start game with Enter (Row 7, mask 128)
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 1.5 {
            set x0 [debug read memory 0xC000]
            set y0 [debug read memory 0xC001]
            set dir0 [debug read memory 0xC007]
            
            # Press P (row 4, bit 5 -> mask 32)
            keymatrixdown 4 32
            after realtime 1.5 {
                keymatrixup 4 32
                set x_after_p [debug read memory 0xC000]
                set dir_after_p [debug read memory 0xC007]
                
                # Press O (row 4, bit 4 -> mask 16)
                keymatrixdown 4 16
                after realtime 1.5 {
                    keymatrixup 4 16
                    set x_after_o [debug read memory 0xC000]
                    set dir_after_o [debug read memory 0xC007]
                    
                    set fp [open [file normalize scratch/keys_test_result.txt] w]
                    puts $fp "START: x=$x0, y=$y0, dir=$dir0"
                    puts $fp "AFTER P: x=$x_after_p, dir=$dir_after_p"
                    puts $fp "AFTER O: x=$x_after_o, dir=$dir_after_o"
                    close $fp
                    screenshot [file normalize scratch/after_test.png]
                    exit
                }
            }
        }
    }
}
after realtime 6.0 run_test
