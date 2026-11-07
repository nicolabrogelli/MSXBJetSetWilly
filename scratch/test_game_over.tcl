after realtime 6.5 {
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Warp to OutALimb (12) by setting current_room=11 and pressing Q
            debug write memory 0xC026 11
            after realtime 0.2 {
                keymatrixdown 4 64
                after realtime 0.3 {
                    keymatrixup 4 64
                    after realtime 1.5 {
                        # Now in OutALimb (12). Set lives = 1
                        debug write memory 0xC00D 1
                        
                        # Walk left to fall and die
                        keymatrixdown 4 16
                        after realtime 3.5 {
                            keymatrixup 4 16
                            # Wait for foot animation and full game over screen
                            after realtime 8.5 {
                                screenshot [file normalize "scratch/game_over_final.png"]
                                quit
                            }
                        }
                    }
                }
            }
        }
    }
}
