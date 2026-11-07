after realtime 4.0 {
    # Press Enter
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            screenshot [file normalize "scratch/west_bedroom_palazzo.png"]
            after realtime 1.0 {
                screenshot [file normalize "scratch/west_bedroom_palazzo2.png"]
                exit
            }
        }
    }
}
