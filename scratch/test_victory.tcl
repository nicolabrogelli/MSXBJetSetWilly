after realtime 6.5 {
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # In Bathroom (32). Let's warp to room 33 by setting current_room=33 and pressing Q -> 34 (MasterBedRoom)
            debug write memory 0xC026 33
            debug write memory 0xC049 1 ; game_objective_completed = 1
            after realtime 0.2 {
                # Press Q
                keymatrixdown 4 64
                after realtime 0.3 {
                    keymatrixup 4 64
                    after realtime 1.5 {
                        # In MasterBedRoom (34). Walk right into bed (Row 4, Bit 5 = P)
                        keymatrixdown 4 32
                        after realtime 2.0 {
                            keymatrixup 4 32
                            after realtime 2.0 {
                                screenshot [file normalize "scratch/victory_captured.png"]
                                quit
                            }
                        }
                    }
                }
            }
        }
    }
}
