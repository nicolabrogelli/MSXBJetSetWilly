catch {set throttle off}
after realtime 1.5 {
    set fp [open [file normalize scratch/pnt_dump.txt] w]
    for {set i 0} {$i < 64} {incr i} {
        puts $fp [format "%04X: %02X" [expr 0x1800 + $i] [debug read "VRAM" [expr 0x1800 + $i]]]
    }
    close $fp
    exit
}
