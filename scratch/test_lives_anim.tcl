after realtime 4.0 {
    keymatrixdown 8 1 ;# Space
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 8 1
    keymatrixup 7 128
}
after realtime 7.5 {
    set f [open [file normalize "scratch/lives_anim_log.txt"] w]
    puts $f "=== LIVES ANIMATION CHECK ==="
    set s 0
    proc check_body {f} {
        global s
        # read first 4 bytes of slot 1 body in PGT (5376)
        set b0 [debug read "VRAM" 5376]
        set b1 [debug read "VRAM" 5377]
        set b2 [debug read "VRAM" 5378]
        set b3 [debug read "VRAM" 5379]
        puts $f [format "Frame %2d: body_bytes=[%d, %d, %d, %d]" $s $b0 $b1 $b2 $b3]
        incr s
        if {$s < 30} {
            after realtime 0.04 [list check_body $f]
        } else {
            close $f
            quit
        }
    }
    check_body $f
}
