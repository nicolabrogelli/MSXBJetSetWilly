after realtime 6.5 {
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Let's test TriggerGameOver
            debug set_register PC 0x62A7
            
            # Wait for foot descent and pause to reach game_over_choice (takes ~3.5 seconds)
            after realtime 4.0 {
                screenshot [file normalize "scratch/game_over_screen.png"]
                
                # Now let's test TriggerVictory
                debug set_register PC 0x648D
                after realtime 1.0 {
                    screenshot [file normalize "scratch/victory_screen.png"]
                    quit
                }
            }
        }
    }
}
