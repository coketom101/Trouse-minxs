if (!tm_playing()) exit;
x += hsp;
anim -= sign(hsp) * 8;
if (place_meeting(x, y, oSolid) || x < -80 || x > oGame.level_w + 80) {
    tm_puff(x, y, c_ltgray, 8);
    instance_destroy();
}
