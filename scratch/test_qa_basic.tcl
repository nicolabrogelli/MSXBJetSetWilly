# Fast-forward BIOS boot
set throttle off

after realtime 1.5 {
    set throttle on
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        
        # Wait 1.0s in Room 32
        after realtime 1.0 {
            # Let's press A (Row 2, Bit 6 = 64) 33 times to wrap backwards from 32 past 0 to 58
            # In TCL we can do a loop or directly write to memory / press keys
            # To test wrap around cleanly:
            # Press A once: 32 -> 31
            keymatrixdown 2 64
            after realtime 0.2 {
                keymatrixup 2 64
                after realtime 0.5 {
                    screenshot [file normalize "scratch/qa_wrap_room31.png"]
                    exit
                }
            }
        }
    }
}
