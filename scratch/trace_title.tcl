after realtime 3.5 {
    set f [open [file normalize scratch/trace_title.txt] w]
    # Check PC
    puts $f [format "PC: 0x%04X" [reg PC]]
    # Read the bytes of TitleTable2 in ROM (0x5F2E)
    puts $f "TitleTable2 bytes in ROM:"
    for {set i 0} {$i < 50} {incr i} {
        puts -nonewline $f [format "%02X " [debug read "memory" [expr {0x5F2E + $i}]]]
    }
    puts $f "\n"
    close $f
    exit
}
