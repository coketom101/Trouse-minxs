if (oGame.state != "play") exit;
time_left -= 1;
image_alpha = (time_left < 70 && (time_left div 6) mod 2 == 0) ? 0.35 : 1;
if (time_left <= 0) {
    tm_puff(x + CELL / 2, y + CELL / 2, make_colour_rgb(170, 130, 255), 6);
    instance_destroy();
}
