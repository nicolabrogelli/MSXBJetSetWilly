after realtime 3.0 {
    set f [open [file normalize scratch/cpu_state.txt] w]
    puts $f "PC: [format "%04X" [reg PC]]"
    puts $f "SP: [format "%04X" [reg SP]]"
    puts $f "AF: [format "%04X" [reg AF]]"
    puts $f "BC: [format "%04X" [reg BC]]"
    puts $f "DE: [format "%04X" [reg DE]]"
    puts $f "HL: [format "%04X" [reg HL]]"
    puts -nonewline $f "Willy memory: "
    for {set addr 0xA6FF} {$addr < 0xA707} {incr addr} {
        puts -nonewline $f [format "%02X " [debug read "memory" $addr]]
    }
    puts $f ""
    for {set r 0} {$r < 8} {incr r} {
        puts $f "R#$r: [format "%02X" [debug read "VDP regs" $r]]"
    }
    close $f
    exit
}
