after realtime 4.0 {
    keymatrixdown 8 1 ;# Space
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 8 1
    keymatrixup 7 128
}

after realtime 15.5 {
    set f [open [file normalize "scratch/turnaround_log.txt"] w]
    puts $f "=== LEFT SAMPLING ==="
    
    set sample_count 0
    proc sample_loop {f} {
        global sample_count
        set sat_addr [expr {0x1B00 + 1 * 4}]
        set y [debug read "VRAM" [expr {$sat_addr + 0}]]
        set x [debug read "VRAM" [expr {$sat_addr + 1}]]
        set pat [debug read "VRAM" [expr {$sat_addr + 2}]]
        
        puts $f [format "Sample %2d: X=%3d, Y=%3d, Pattern=%2d" $sample_count $x $y $pat]
        incr sample_count
        if {$sample_count < 50} {
            after realtime 0.05 [list sample_loop $f]
        } else {
            close $f
            quit
        }
    }
    sample_loop $f
}
