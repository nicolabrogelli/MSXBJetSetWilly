after realtime 3.5 {
    set f [open [file normalize scratch/vram_dump.txt] w]
    set dev "VRAM"
    for {set r 0} {$r < 24} {incr r} {
        set has_pgt 0
        set has_pct 0
        for {set addr [expr {$r * 256}]} {$addr < [expr {($r + 1) * 256}]} {incr addr} {
            if {[debug read $dev $addr] != 0} { set has_pgt 1 }
            if {[debug read $dev [expr {$addr + 0x2000}]] != 0x11} { set has_pct 1 }
        }
        puts $f [format "Row %2d: PGT=%d, PCT=%d" $r $has_pgt $has_pct]
    }
    close $f
    exit
}
