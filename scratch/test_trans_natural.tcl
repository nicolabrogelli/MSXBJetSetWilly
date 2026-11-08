set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter on Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.8 {
            # In Conservatory Roof: walk left down the ramp
            keymatrixdown 8 16
            
            # Walk for 4.2 seconds down the ramp into Orangery
            after realtime 3.5 {
                screenshot [file normalize "scratch/nat_01_roof.png"]
            }
            after realtime 4.2 {
                screenshot [file normalize "scratch/nat_02_transition.png"]
            }
            after realtime 4.8 {
                screenshot [file normalize "scratch/nat_03_orangery.png"]
                keymatrixup 8 16
                exit
            }
        }
    }
}
