proc diag_state {} {
    set x [debug read memory 0xC000]
    set y [debug read memory 0xC001]
    set dx [debug read memory 0xC026]
    set dy [debug read memory 0xC027]
    set timer [debug read memory 0xC02A]
    set lives [debug read memory 0xC009]
    set room [debug read memory 0xC022]
    set cnt [debug read memory 0xC020]
    return "room=$room, pos=($x,$y), drawn=($dx,$dy), timer=$timer, lives=$lives, cnt=$cnt"
}

proc test_freeze {} {
    # Start game with Enter
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 1.5 {
            set fp [open [file normalize scratch/freeze_diag2.txt] w]
            puts $fp "BEFORE: [diag_state]"
            
            # Press Q (Row 5, bit 2 -> mask 4) or A (Row 2, bit 6 -> mask 64)
            # Wait, let's test pressing A!
            # In MSX keyboard matrix:
            # Row 2, bit 6: key 'A'
            keymatrixdown 2 64
            after realtime 0.3 {
                keymatrixup 2 64
                after realtime 0.5 {
                    puts $fp "AFTER 0.5s: [diag_state]"
                    after realtime 1.0 {
                        puts $fp "AFTER 1.5s: [diag_state]"
                        after realtime 1.0 {
                            puts $fp "AFTER 2.5s: [diag_state]"
                            close $fp
                            screenshot [file normalize scratch/offlicence_screen2.png]
                            exit
                        }
                    }
                }
            }
        }
    }
}
after realtime 6.0 test_freeze
