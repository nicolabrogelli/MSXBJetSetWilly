after realtime 3.5 {
    set f [open [file normalize scratch/check_all.txt] "w"]
    for {set r 0} {$r < 24} {incr r} {
        set count 0
        for {set c 0} {$c < 32} {incr c} {
            set pgt_addr [expr {$r * 256 + $c * 8}]
            for {set b 0} {$b < 8} {incr b} {
                if {[debug read "VRAM" [expr {$pgt_addr + $b}]] != 0} {
                    incr count
                }
            }
        }
        puts $f [format "Row %2d non-zero bytes: %d" $r $count]
    }
    close $f
    exit
}
