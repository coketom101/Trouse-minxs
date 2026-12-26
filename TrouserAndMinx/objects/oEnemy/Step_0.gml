if (oGame.state != "play") exit;
anim += 0.1;
if (tm_on_floor()) {
    vsp = 0;
    part_x += walk * face;
    var _mx = round(part_x);
    part_x -= _mx;
    // look just past our feet: is there still floor there?
    var _toe = x + face * 30;
    var _ahead = position_meeting(_toe, y + 4, oSolid) || position_meeting(_toe, y + 4, oThin);
    if (!_ahead || !tm_move_x(_mx) || x < 30 || x > oGame.level_w - 30) {
        face = -face;
        part_x = 0;
        x = clamp(x, 30, oGame.level_w - 30);
    }
} else {
    vsp = min(vsp + 0.8, MAX_FALL);
    tm_move_y(round(vsp));
    if (y > oGame.level_h + 200) instance_destroy();
}
