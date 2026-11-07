catch {set throttle off}
after realtime 1.5 {
    screenshot [file normalize "scratch/title_render_test.png"]
    exit
}
