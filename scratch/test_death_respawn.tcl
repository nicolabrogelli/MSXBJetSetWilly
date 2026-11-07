proc test_death {} {
    # Start game with Enter (Row 7, mask 128)
    keymatrixdown 7 128
    after realtime 1.0 {
        keymatrixup 7 128
        after realtime 1.5 {
            # Trigger normal respawn
            reg PC 0x6094
            # Wait 3.5 seconds for death pause (0.5s) + safety timer (1.0s) + standstill (2.0s)
            after realtime 3.5 {
                screenshot [file normalize scratch/willy_respawn_still.png]
                exit
            }
        }
    }
}
after realtime 6.0 test_death
