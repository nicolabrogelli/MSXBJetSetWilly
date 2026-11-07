proc verify_game {} {
    screenshot [file normalize "scratch/title_screen_ascii16.png"]
    # Press Enter (Row 7, Bit 7 = 128)
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 2.0 {
            screenshot [file normalize "scratch/gameplay_ascii16.png"]
            exit
        }
    }
}
after realtime 7.0 verify_game
