set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter on Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.5 {
            # Walk left to die in Room 12
            keymatrixdown 8 16
            after realtime 2.0 {
                keymatrixup 8 16
            }
            # Wait for Game Over screen to finish animation and enter prompt
            after realtime 7.0 {
                screenshot [file normalize "scratch/verify_yn_prompt.png"]
                # Press 'Y' (Matrix row 5, bit 64)
                keymatrixdown 5 64
                after realtime 0.5 {
                    keymatrixup 5 64
                    after realtime 1.5 {
                        screenshot [file normalize "scratch/verify_yn_respawned.png"]
                        exit
                    }
                }
            }
        }
    }
}
