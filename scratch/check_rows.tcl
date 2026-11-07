after realtime 3.5 {
    set f [open [file normalize scratch/check_rows.txt] "w"]
    for {set r 14} {$r <= 20} {incr r} {
        set s ""
        for {set c 0} {$c < 32} {incr c} {
            set pgt_addr [expr {$r * 256 + $c * 8}]
            set col_addr [expr {0x2000 + $r * 256 + $c * 8}]
            set b0 [debug read "VRAM" $pgt_addr]
            set col [debug read "VRAM" $col_addr]
            append s [format "%02X:%02X " $b0 $col]
        }
        puts $f [format "Row %2d: %s" $r $s]
    }
    close $f
    exit
}
