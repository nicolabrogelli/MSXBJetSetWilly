# test_type.tcl
after realtime 4.0 {
    type " "
}
after realtime 7.0 {
    set sat_addr 0x1B00
    set wy [debug read "VRAM" 0x1B00]
    set wx [debug read "VRAM" 0x1B01]
    set f [open [file normalize "scratch/type_result.txt"] w]
    puts $f "Willy: ($wx,$wy)"
    close $f
    screenshot [file normalize "scratch/type_result.png"]
    quit
}
