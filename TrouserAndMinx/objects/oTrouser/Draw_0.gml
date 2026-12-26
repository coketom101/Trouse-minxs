if (safe_time > 0 && (safe_time div 5) mod 2 == 1) exit;
var _spr = sTrouserIdle;
var _frame = (current_time div 400) mod 2;
if (oGame.state == "won") {
    _spr = sTrouserAir;
    _frame = 2;
} else if (!was_on_floor) {
    _spr = sTrouserAir;
    _frame = vsp < 0 ? 0 : 1;
} else if (abs(hsp) > 0.5) {
    _spr = sTrouserRun;
    _frame = floor(run_t) mod 6;
}
draw_sprite_ext(_spr, _frame, x, y, face * (2 - squash), squash, 0, image_blend, 1);
if (throw_t > 0) draw_sprite_ext(sShot, 0, x + face * 26, y - 36, 1, 1, throw_t * 30, c_white, throw_t / 12);
