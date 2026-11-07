after realtime 3.5 {
    screenshot [file normalize scratch/title_test.png]
    keymatrixdown 8 1
    after realtime 0.3 {
        keymatrixup 8 1
        after realtime 2 {
            screenshot [file normalize scratch/room_test.png]
            exit
        }
    }
}
