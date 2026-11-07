after realtime 6.5 {
    # Press Enter to start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            set fp [open [file normalize "scratch/jump_test_output_left.txt"] w]
            set r0 [debug read memory 0xC026]
            puts $fp "GAME STARTED: room=$r0"
            flush $fp

            # Set current_room to 58 and press Q to warp to Room 0 (The Off Licence)
            debug write memory 0xC026 58
            keymatrixdown 4 64
            after realtime 0.3 {
                keymatrixup 4 64
                after realtime 0.8 {
                    set r_off [debug read memory 0xC026]
                    puts $fp "WARPED TO OFF LICENCE: room=$r_off"
                    flush $fp

                    # In The Off Licence (room 0), place Willy at x=18, y=104 (near left boundary)
                    debug write memory 0xC000 18
                    debug write memory 0xC001 104

                    # Walk left (O: Row 4, bit 4 = 16)
                    keymatrixdown 4 16

                    # Jump left (Z: Row 5, bit 7 = 128)
                    after realtime 0.08 {
                        keymatrixdown 5 128
                        after realtime 0.15 {
                            keymatrixup 5 128
                        }
                    }

                    set step 0
                    proc log_step {fp} {
                        global step
                        incr step
                        set r [debug read memory 0xC026]
                        set x [debug read memory 0xC000]
                        set y [debug read memory 0xC001]
                        set vy [debug read memory 0xC00E]
                        set og [debug read memory 0xC00F]
                        set jd [debug read memory 0xC014]
                        set jf [debug read memory 0xC015]

                        if {$vy > 127} { set vy [expr {$vy - 256}] }

                        puts $fp "STEP $step: room=$r, x=$x, y=$y, vy=$vy, on_ground=$og, jump_dir=$jd, jump_frame=$jf"
                        flush $fp

                        if {$step < 60} {
                            after realtime 0.04 [list log_step $fp]
                        } else {
                            keymatrixup 4 16
                            close $fp
                            screenshot [file normalize "scratch/jump_test_offlicence_to_bridge.png"]
                            quit
                        }
                    }

                    after realtime 0.05 [list log_step $fp]
                }
            }
        }
    }
}
