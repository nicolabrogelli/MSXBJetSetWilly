after realtime 2.0 {
    # Press Enter to start
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            screenshot [file normalize "scratch/asm_gameplay.png"]
            quit
        }
    }
}
