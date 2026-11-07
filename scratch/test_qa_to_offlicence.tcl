proc get_state {} {
    set x [debug read memory 0xC000]
    set y [debug read memory 0xC001]
    set dx [debug read memory 0xC03B]
    set dy [debug read memory 0xC03C]
    set timer [debug read memory 0xC040]
    set room [debug read memory 0xC026]
    set pc [reg PC]
    return "room=$room, pos=($x,$y), drawn=($dx,$dy), timer=$timer, PC=$pc"
}

proc test_a_to_0 {} {
    # Start game with Enter
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Set current_room to 1
            debug write memory 0xC026 1
            
            # Press A (Row 2, bit 6 = 64)
            keymatrixdown 2 64
            after realtime 0.3 {
                keymatrixup 2 64
                
                # Check state over next few seconds
                set fp [open [file normalize scratch/offlicence_flow.txt] w]
                puts $fp "t+0.5s: [get_state]"
                after realtime 0.5 {
                    puts $fp "t+1.0s: [get_state]"
                    after realtime 0.5 {
                        puts $fp "t+1.5s: [get_state]"
                        after realtime 0.5 {
                            puts $fp "t+2.0s: [get_state]"
                            close $fp
                            screenshot [file normalize scratch/offlicence_a_test.png]
                            exit
                        }
                    }
                }
            }
        }
    }
}
after realtime 6.0 test_a_to_0
