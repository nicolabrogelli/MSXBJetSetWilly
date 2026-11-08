set throttle off
after realtime 1.5 {
    set throttle on
    # Press Enter on Title screen
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 0.5 {
            # In Bathroom: walk left towards Top Landing (Room 33)
            keymatrixdown 8 16
            
            # Take screenshots during the transition
            for {set i 1} {$i <= 10} {incr i} {
                after realtime [expr {2.0 + $i * 0.1}] "screenshot [file normalize scratch/trans_$i.png]"
            }
            
            after realtime 3.5 {
                keymatrixup 8 16
                exit
            }
        }
    }
}
