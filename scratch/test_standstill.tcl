proc test_still {} {
    # Start game with Enter (Row 7, mask 128)
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        # Now we are in the room. Wait 3.0 seconds WITHOUT touching anything.
        after realtime 3.0 {
            screenshot [file normalize scratch/willy_still_test.png]
            exit
        }
    }
}
after realtime 6.0 test_still
