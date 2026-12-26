if (!tm_playing()) exit;
x += hsp;
image_angle -= sign(hsp) * 18;
var _hit = instance_place(x, y, oEnemy);
if (_hit != noone) {
    with (_hit) event_user(0);
    oGame.freeze = 3;
    oGame.shake = 4;
    tm_sound(sndStomp);
    instance_destroy();
    exit;
}
if (place_meeting(x, y, oSolid) || x < -50 || x > oGame.level_w + 50) {
    tm_puff(x, y, c_yellow, 5);
    instance_destroy();
}
