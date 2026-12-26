// Begin Step: move before Trouser does, so riding feels solid.
if (!tm_playing()) exit;
var _gone = (upright ? y - home_y : x - home_x) * dir;
part += clamp((MOVER_RANGE * CELL - _gone) / 24, 0.5, MOVER_SPEED);   // slow down gently at the ends
var _steps = floor(part);
part -= _steps;
repeat (_steps) {
    var _nx = x + (upright ? 0 : dir);
    var _ny = y + (upright ? dir : 0);
    _gone = (upright ? _ny - home_y : _nx - home_x) * dir;
    if (_gone > MOVER_RANGE * CELL || place_meeting(_nx, _ny, oSolid) || place_meeting(_nx, _ny, oThin) || _nx < CELL || _nx > oGame.level_w - CELL) {
        dir = -dir;
        part = 0;
        break;
    }
    var _rider = oTrouser.vsp >= 0 && oTrouser.y == y && abs(oTrouser.x - x) < 80;
    x = _nx;
    y = _ny;
    if (_rider) {
        var _d = dir;
        if (!upright) { with (oTrouser) tm_move_x(_d); }
        else if (_d < 0) { with (oTrouser) tm_move_y(-1); }
        else { with (oTrouser) { if (!place_meeting(x, y + 1, oSolid)) y += 1; } }
    }
}
