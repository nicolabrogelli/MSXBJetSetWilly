set log_file [open [file normalize "scratch/all_keys_results.txt"] w]

proc finish_test {status} {
    global log_file
    puts $log_file "STATUS: $status"
    close $log_file
    exit
}

after realtime 6.0 {
    # Start game with Enter
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            set x0 [debug read memory 0xC000]
            set y0 [debug read memory 0xC001]
            puts $log_file "START: x=$x0, y=$y0"
            
            # 1. Press O (Left) for 1.2s
            keymatrixdown 4 16
            after realtime 1.2 {
                keymatrixup 4 16
                set x_after_o [debug read memory 0xC000]
                puts $log_file "AFTER O (Left): x=$x_after_o (delta [expr {$x_after_o - $x0}])"
                screenshot [file normalize "scratch/verify_o.png"]
                
                # 2. Press P (Right) for 2.0s
                keymatrixdown 4 32
                after realtime 2.0 {
                    keymatrixup 4 32
                    set x_after_p [debug read memory 0xC000]
                    puts $log_file "AFTER P (Right): x=$x_after_p (delta [expr {$x_after_p - $x_after_o}])"
                    screenshot [file normalize "scratch/verify_p.png"]
                    
                    # 3. Press Space (Jump)
                    keymatrixdown 8 1
                    after realtime 0.3 {
                        keymatrixup 8 1
                        after realtime 0.3 {
                            set y_jump [debug read memory 0xC001]
                            puts $log_file "AFTER SPACE (Jump): y=$y_jump (delta [expr {$y_jump - $y0}])"
                            screenshot [file normalize "scratch/verify_jump.png"]
                            finish_test "SUCCESS"
                        }
                    }
                }
            }
        }
    }
}
