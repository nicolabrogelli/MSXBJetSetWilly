
proc check_start {} {
    # press Space (row 8 bit 0 -> mask 1) and Enter (row 7 bit 7 -> mask 128)
    keymatrixdown 7 128
    keymatrixdown 8 1
    after realtime 0.5 {
        keymatrixup 7 128
        keymatrixup 8 1
        after realtime 1.0 {
            screenshot [file normalize scratch/after_start.png]
            exit
        }
    }
}
after realtime 6.0 check_start
