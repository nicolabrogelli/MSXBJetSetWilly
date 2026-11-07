# Log Input_CheckCtrl execution
set f [open [file normalize "scratch/trace_input.txt"] w]

set bp1 [debug set_bp 0x4064 {} {
    # start of Input_CheckCtrl
}]

# 0x410C is .process_direction where D is computed!
set bp2 [debug set_bp 0x410C {} {
    global f
    set d_reg [reg D]
    set a_reg [reg A]
    set b_reg [reg B]
    puts $f "At process_direction: D=$d_reg (bin [format %08b $d_reg]), A=$a_reg, B=$b_reg"
}]

after realtime 6.0 {
    # Start game
    keymatrixdown 7 128
    after realtime 0.5 {
        keymatrixup 7 128
        after realtime 1.5 {
            puts $f "--- PRESSING P ---"
            keymatrixdown 4 32
            after realtime 0.5 {
                keymatrixup 4 32
                puts $f "--- PRESSING O ---"
                keymatrixdown 4 16
                after realtime 0.5 {
                    keymatrixup 4 16
                    after realtime 0.5 {
                        close $f
                        exit
                    }
                }
            }
        }
    }
}
