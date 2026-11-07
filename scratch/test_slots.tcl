after realtime 3.0 {
    set f [open [file normalize scratch/slots_info.txt] w]
    puts $f "Cartridge slot: [debug read "slotted memory" 0x4000]"
    puts $f "Page 1 slot (0x4000): [debug read "slotted memory" 0x4000]"
    puts $f "Page 2 slot (0x8000): [debug read "slotted memory" 0x8000]"
    puts $f "Page 3 slot (0xC000): [debug read "slotted memory" 0xC000]"
    close $f
    exit
}
