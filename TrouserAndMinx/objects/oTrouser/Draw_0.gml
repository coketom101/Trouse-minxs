// the dash leaves a fading trail
for (var _i = 0; _i < array_length(trail); _i++) {
    var _t = trail[_i];
    tm_sprite(sTrouserDash, 0, _t.x, _t.y, _t.face, 1, 0, make_colour_rgb(120, 225, 255), _t.fade * 0.5);
}
if (safe_time > 0 && (safe_time div 5) mod 2 == 1) exit;
if (was_on_floor) tm_sprite(sShadow, 0, x, y, 0.9, 1, 0, c_white, 0.8);
var _spr = sTrouserIdle;
var _frame = (current_time div 400) mod 2;
var _look = face;
if (oGame.state == "won") {
    _spr = sTrouserAir;
    _frame = 2;
} else if (dash_t > 0) {
    _spr = sTrouserDash;
    _frame = 0;
} else if (sliding) {
    _spr = sTrouserSlide;
    _frame = 0;
    _look = wall;
} else if (!was_on_floor) {
    _spr = sTrouserAir;
    _frame = vsp < 0 ? 0 : 1;
} else if (abs(hsp) > 0.5) {
    _spr = sTrouserRun;
    _frame = floor(run_t) mod 8;
}
tm_sprite(_spr, _frame, x, y, _look * (2 - squash), squash, 0, image_blend, 1);
if (throw_t > 0) tm_sprite(sShot, 0, x + face * 26, y - 36, 1, 1, throw_t * 30, c_white, throw_t / 12);
