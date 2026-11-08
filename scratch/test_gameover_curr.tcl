set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter on Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.5 {
            screenshot [file normalize "scratch/curr_01_limb.png"]
            # Walk left (Matrix row 8, bit 16 = Left arrow)
            keymatrixdown 8 16
            after realtime 2.0 {
                keymatrixup 8 16
                screenshot [file normalize "scratch/curr_02_falling.png"]
            }
            after realtime 4.0 {
                screenshot [file normalize "scratch/curr_03_foot.png"]
            }
            after realtime 6.0 {
                screenshot [file normalize "scratch/curr_04_gameover.png"]
                exit
            }
        }
    }
}
