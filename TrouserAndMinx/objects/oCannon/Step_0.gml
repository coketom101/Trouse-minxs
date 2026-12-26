if (!tm_playing()) exit;
if (kick > 0) kick -= 1;
var _far = oTrouser.x - x;
if (abs(_far) > 60) face = sign(_far);
wait -= 1;
if (wait <= 0) {
    wait = CANNON_REST;
    // only bother if Trouser is close enough to see it
    if (abs(_far) < 900 && !place_meeting(x + face * CELL * 0.6, y, oSolid)) {
        var _b = tm_make(x + face * 46, y, 40, oBall);
        _b.hsp = face * BALL_SPEED;
        kick = 10;
        tm_puff(_b.x, _b.y, c_white, 8);
        tm_sound(sndCannon);
    }
}
