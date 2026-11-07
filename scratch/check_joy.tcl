set f [open "scratch/joy_check.txt" a]
puts $f "=== Machine: [machine_info description] ==="
puts $f "joystickport1: [plug joystickport1]"
puts $f "joystickport2: [plug joystickport2]"
close $f
exit
