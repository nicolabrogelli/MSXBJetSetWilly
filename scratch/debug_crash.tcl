set throttle off
after realtime 1.5 {
    keymatrixdown 7 128
    after realtime 0.3 {
        keymatrixup 7 128
        after realtime 1.5 {
            keymatrixdown 8 16
            after realtime 0.5 {
                set pc [reg PC]
                set sp [reg SP]
                set b6000 [debug read "Memory" 0x6000]
                set b8000 [debug read "Memory" 0x8000]
                set disasm [lrange [debug disasm $pc 10] 0 end]
                puts "PC: [format 0x%04X $pc] SP: [format 0x%04X $sp]"
                puts "Mem at 0x8000: $b8000"
                puts "Disasm: $disasm"
                exit
            }
        }
    }
}
