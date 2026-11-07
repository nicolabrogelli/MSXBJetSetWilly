after realtime 3.5 {
    set f [open [file normalize scratch/vram_dump.txt] w]
    set dev "VRAM"
    puts $f "--- WILLY PGT (0x0768..0x0777) ---"
    for {set addr 0x0768} {$addr < 0x0778} {incr addr} {
        puts -nonewline $f [format "%02X " [debug read $dev $addr]]
    }
    puts $f "\n--- WILLY PCT (0x2768..0x2777) ---"
    for {set addr 0x2768} {$addr < 0x2778} {incr addr} {
        puts -nonewline $f [format "%02X " [debug read $dev $addr]]
    }
    puts $f "\n--- MARIA PGT (0x0788..0x07A7) ---"
    for {set addr 0x0788} {$addr < 0x07A8} {incr addr} {
        puts -nonewline $f [format "%02X " [debug read $dev $addr]]
    }
    puts $f "\n--- MARIA PCT (0x2788..0x27A7) ---"
    for {set addr 0x2788} {$addr < 0x27A8} {incr addr} {
        puts -nonewline $f [format "%02X " [debug read $dev $addr]]
    }
    puts $f "\n"
    close $f
    exit
}
