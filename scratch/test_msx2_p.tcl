after realtime 6.0 {
    # Press Enter
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 2.0 {
            screenshot [file normalize "scratch/msx2_step1.png"]
            # Press P
            keymatrixdown 4 32
            after realtime 2.0 {
                keymatrixup 4 32
                screenshot [file normalize "scratch/msx2_step2.png"]
                exit
            }
        }
    }
}
