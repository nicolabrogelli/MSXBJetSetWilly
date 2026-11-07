after realtime 5.0 {
    # Press Space
    keymatrixdown 8 1
    after realtime 0.3 {
        keymatrixup 8 1
        after realtime 2.0 {
            screenshot [file normalize "scratch/asm_ingame.png"]
            quit
        }
    }
}
