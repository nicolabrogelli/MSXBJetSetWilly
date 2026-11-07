set mach [machine_info manufacturer]
set mach_code [machine_info code]

proc do_step_1 {} {
    global mach_code
    # Press Enter to start
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 2.0 {
            screenshot [file normalize "scratch/${mach_code}_1_start.png"]
            set x0 [debug read memory 0xC000]
            set y0 [debug read memory 0xC001]
            
            # Now press P for 2 seconds
            keymatrixdown 4 32
            after realtime 2.0 {
                keymatrixup 4 32
                screenshot [file normalize "scratch/${mach_code}_2_after_p.png"]
                set xp [debug read memory 0xC000]
                
                # Now press O for 2 seconds
                keymatrixdown 4 16
                after realtime 2.0 {
                    keymatrixup 4 16
                    screenshot [file normalize "scratch/${mach_code}_3_after_o.png"]
                    set xo [debug read memory 0xC000]
                    
                    set fp [open [file normalize "scratch/${mach_code}_results.txt"] w]
                    puts $fp "Machine: $mach_code"
                    puts $fp "Initial: x=$x0, y=$y0"
                    puts $fp "After P: x=$xp"
                    puts $fp "After O: x=$xo"
                    close $fp
                    exit
                }
            }
        }
    }
}

after realtime 6.0 do_step_1
