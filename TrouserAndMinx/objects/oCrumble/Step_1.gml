if (!tm_playing()) exit;
grow = min(1, grow + 0.1);
if (gone > 0) {
    gone -= 1;
    if (gone == 0) {
        x = home_x;
        grow = 0;
        // wait a bit longer if Trouser is in the way
        if (place_meeting(x, y, oTrouser)) { x = -10000; gone = 10; }
    }
    exit;
}
if (shaking == 0 && place_meeting(x, y - 1, oTrouser)) {
    shaking = CRUMBLE_FRAMES;
    tm_sound(sndCrumble);
}
if (shaking > 0) {
    shaking -= 1;
    if (shaking == 0) {
        gone = CRUMBLE_BACK;
        tm_puff(x + CELL / 2, y + CELL / 2, make_colour_rgb(214, 170, 130), 14);
        x = -10000;   // off the edge of the world until it grows back
    }
}
