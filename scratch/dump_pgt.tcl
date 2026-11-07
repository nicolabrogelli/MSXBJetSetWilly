catch {set throttle off}
after realtime 1.5 {
    set fp [open [file normalize scratch/pgt_dump.txt] w]
    for {set i 0} {$i < 512} {incr i 8} {
        set bytes ""
        for {set b 0} {$b < 8} {incr b} {
            append bytes [format "%02X " [debug read "VRAM" [expr 0x0000 + $i + $b]]]
        }
        set colbytes ""
        for {set b 0} {$b < 8} {incr b} {
            append colbytes [format "%02X " [debug read "VRAM" [expr 0x2000 + $i + $b]]]
        }
        puts $fp [format "%04X: %s | %s" $i $bytes $colbytes]
    }
    close $fp
    exit
}
