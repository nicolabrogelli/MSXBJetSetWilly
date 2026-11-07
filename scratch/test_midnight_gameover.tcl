set logfile [open [file normalize "scratch/test_midnight_log.txt"] "w"]

after realtime 6.5 {
    # Press Return to start
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            # In game. Set time to 11:59 PM (hours=11, minutes=59, period=1)
            debug write memory 0xC044 11
            debug write memory 0xC045 59
            debug write memory 0xC046 1
            puts $logfile "Set time to 11:59 PM."
            flush $logfile
            after realtime 2.5 {
                set h [debug read memory 0xC044]
                set m [debug read memory 0xC045]
                set p [debug read memory 0xC046]
                set go [debug read memory 0xC043]
                puts $logfile "After tick: $h:$m (period $p), game_over_active: $go"
                flush $logfile
                after realtime 3.0 {
                    screenshot [file normalize "scratch/gameover_midnight.png"]
                    set go2 [debug read memory 0xC043]
                    puts $logfile "Final: game_over_active: $go2"
                    close $logfile
                    quit
                }
            }
        }
    }
}
