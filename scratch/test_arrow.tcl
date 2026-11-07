after realtime 6.0 {
    # Start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 2.0 {
            screenshot [file normalize "scratch/arrow_step1.png"]
            # Press Arrow Left: Row 8, bit 4 -> mask 16
            keymatrixdown 8 16
            after realtime 2.0 {
                keymatrixup 8 16
                screenshot [file normalize "scratch/arrow_step2.png"]
                exit
            }
        }
    }
}
