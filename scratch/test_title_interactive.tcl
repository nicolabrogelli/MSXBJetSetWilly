catch {set throttle off}

# At 1.2s: snapshot standard
after realtime 1.2 {
    screenshot [file normalize "scratch/title_step1_std.png"]
    # Press S (Row 5, Bit 1) or Left Arrow (Row 8, Bit 4 -> mask 16)
    keymatrixdown 8 16
    after realtime 0.2 {
        keymatrixup 8 16
        after realtime 0.5 {
            screenshot [file normalize "scratch/title_step2_pyjama.png"]
            # Now press Enter (Row 7, Bit 7 -> mask 128)
            keymatrixdown 7 128
            after realtime 0.2 {
                keymatrixup 7 128
                after realtime 1.5 {
                    screenshot [file normalize "scratch/title_step3_gameplay.png"]
                    exit
                }
            }
        }
    }
}
