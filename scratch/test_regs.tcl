after realtime 1.0 {
    set f [open [file normalize scratch/vdp_regs.txt] w]
    for {set r 0} {$r < 8} {incr r} {
        puts $f "R#$r: [format "%02X" [debug read "VDP regs" $r]]"
    }
    close $f
    exit
}
