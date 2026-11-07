set f [open [file normalize "scratch/trace_snsmat.txt"] w]

# 0x40A7: after SNSMAT row 8
debug set_bp 0x40A7 {} {
    global f
    set a [reg A]
    puts $f "Row 8 returned: [format %02X $a] (bin [format %08b $a])"
}

# 0x40B5: after SNSMAT row 4 (O key check)
debug set_bp 0x40B5 {} {
    global f
    set a [reg A]
    puts $f "  Check O: Row 4 returned [format %02X $a] (bit 4 is [expr {($a >> 4) & 1}])"
}

# 0x40C8: after SNSMAT row 4 (P key check)
debug set_bp 0x40C8 {} {
    global f
    set a [reg A]
    puts $f "  Check P: Row 4 returned [format %02X $a] (bit 5 is [expr {($a >> 5) & 1}])"
}

after realtime 6.0 {
    # Start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            puts $f "=== PRESSING P ==="
            keymatrixdown 4 32
            after realtime 0.2 {
                keymatrixup 4 32
                puts $f "=== PRESSING O ==="
                keymatrixdown 4 16
                after realtime 0.2 {
                    keymatrixup 4 16
                    after realtime 0.1 {
                        close $f
                        exit
                    }
                }
            }
        }
    }
}
