set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter on Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.8 {
            screenshot [file normalize "scratch/before_q.png"]
            # Press 'Q' (Matrix row 4, bit 64)
            keymatrixdown 4 64
            
            # Take consecutive screenshots every 30ms immediately after pressing Q
            for {set i 1} {$i <= 10} {incr i} {
                after realtime [expr {$i * 0.03}] "screenshot [file normalize scratch/q_step_$i.png]"
            }
            
            after realtime 0.5 {
                keymatrixup 4 64
                screenshot [file normalize "scratch/after_q.png"]
                exit
            }
        }
    }
}
