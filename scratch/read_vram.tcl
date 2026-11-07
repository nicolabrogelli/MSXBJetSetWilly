after realtime 3.5 {
    set f [open [file normalize scratch/title_vram.txt] "w"]
    for {set r 0} {$r < 24} {incr r} {
        set line ""
        for {set c 0} {$c < 32} {incr c} {
            set addr [expr {0x1800 + $r * 32 + $c}]
            set char [debug read "VRAM" $addr]
            set pgt_addr [expr {int($r / 8) * 0x800 + $char * 8}]
            set has_pixels 0
            for {set b 0} {$b < 8} {incr b} {
                set byte [debug read "VRAM" [expr {$pgt_addr + $b}]]
                if {$byte != 0} { set has_pixels 1 }
            }
            if {$has_pixels} {
                append line "#"
            } else {
                append line "."
            }
        }
        puts $f [format "Row %2d: %s" $r $line]
    }
    close $f
    exit
}
