after realtime 6.0 {
    # Press Enter
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 2.0 {
            screenshot [file normalize "scratch/msx1_o_step1.png"]
            # Press O: Row 4, bit 4 -> mask 16
            keymatrixdown 4 16
            after realtime 2.0 {
                keymatrixup 4 16
                screenshot [file normalize "scratch/msx1_o_step2.png"]
                exit
            }
        }
    }
}
