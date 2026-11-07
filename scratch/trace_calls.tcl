set f [open [file normalize scratch/trace_calls.txt] w]
set bp [debug set_bp 0x45BA {} {
    set r [reg B]
    set c [reg C]
    set len [reg E]
    set col [reg D]
    set str_ptr [reg HL]
    puts $::f [format "PrintString: Row=%d, Col=%d, Len=%d, Color=0x%02X, StrPtr=0x%04X" $r $c $len $col $str_ptr]
}]
after realtime 6.0 {
    debug remove_bp $bp
    close $f
    exit
}
