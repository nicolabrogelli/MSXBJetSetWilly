proc wait_frames {n} {
    for {set i 0} {$i < $n} {incr i} {
        after "frame"
    }
}

# Fast forward
set speed 9999
catch {set throttle off}

# Wait title
wait_frames 30

# Press Space to start
keymatrixdown 8 1
wait_frames 5
keymatrixup 8 1
wait_frames 20

# Press 'A' 20 times (Row 2, bit 6)
# Each press: keymatrixdown 2 64, wait 3, up, wait 3
for {set i 0} {$i < 20} {incr i} {
    keymatrixdown 2 64
    wait_frames 3
    keymatrixup 2 64
    wait_frames 3
}

wait_frames 20

set r12 [peek 0xC026]
set ptr12 [format "0x%04X" [peek16 0xC030]]
set b12 [peek 0xC871]

set fp [open "scratch/death_log.txt" "w"]
puts $fp "BEFORE DEATH: room=$r12 (expected 12), room_ptr=$ptr12, bank=$b12"
close $fp

# Screenshot before death
catch {screenshot "scratch/before_death.png"}

# Trigger WillyDies (PC = 0x6274)
set_register PC 0x6274

# Wait for respawn (normal_respawn pauses 25 frames, then redraws)
wait_frames 50

set r_after [peek 0xC026]
set ptr_after [format "0x%04X" [peek16 0xC030]]
set b_after [peek 0xC871]

set fp [open "scratch/death_log.txt" "a"]
puts $fp "AFTER RESPAWN: room=$r_after, room_ptr=$ptr_after, bank=$b_after"
close $fp

catch {screenshot "scratch/after_death.png"}

quit
