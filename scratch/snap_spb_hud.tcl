after realtime 4.0 {
    keymatrixdown 8 1 ;# Space
    keymatrixdown 7 128 ;# Enter
}
after realtime 6.0 {
    keymatrixup 8 1
    keymatrixup 7 128
}
after realtime 7.5 {
    screenshot [file normalize "scratch/spb_ingame_hud.png"]
    quit
}
