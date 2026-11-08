set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter to start game from Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.5 {
            screenshot [file normalize "scratch/go_start.png"]
            # Walk right into hazard or enemy
            keymatrixdown 8 32
            after realtime 2.0 {
                keymatrixup 8 32
                screenshot [file normalize "scratch/go_walk.png"]
                after realtime 3.0 {
                    screenshot [file normalize "scratch/go_after.png"]
                    exit
                }
            }
        }
    }
}
