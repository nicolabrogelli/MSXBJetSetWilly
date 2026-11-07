set throttle off
after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            set f [open [file normalize "scratch/dump_mb.txt"] w]
            # Willy start
            set wx [debug read memory 0xc320]
            set wy [debug read memory 0xc322]
            puts $f "Willy: ($wx, $wy)"
            # Dump row 13, 14, 15 for cols 20..26
            for {set r 12} {$r <= 15} {incr r} {
                set line "Row $r: "
                for {set c 20} {$c <= 26} {incr c} {
                    set v [debug read memory [expr {0xc3e2 + $r * 32 + $c}]]
                    append line [format "%d " $v]
                }
                puts $f $line
            }
            close $f
            exit
        }
    }
}
