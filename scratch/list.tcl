set f [open [file normalize scratch/debug_list.txt] "w"]
puts $f [debug list]
close $f
exit
