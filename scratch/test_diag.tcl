after realtime 1.0 {
    set f [open [file normalize scratch/diag.txt] w]
    puts $f "Machines: [machine_info list]"
    close $f
    exit
}
