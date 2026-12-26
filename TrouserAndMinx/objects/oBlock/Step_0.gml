if (oGame.state != "play") exit;

if (held) {
    if (!global.hand_down) {
        held = false;
    } else {
        // slide towards the mouse, but not faster than DRAG_SPEED
        var _dx = clamp(round(global.hand_x - CELL / 2 - x), -DRAG_SPEED, DRAG_SPEED);
        var _dy = clamp(round(global.hand_y - CELL / 2 - y), -DRAG_SPEED, DRAG_SPEED);
        var _dir = sign(_dx);
        repeat (abs(_dx)) {
            if (x + _dir < 0 || x + _dir > oGame.level_w - CELL) break;
            if (place_meeting(x + _dir, y, oSolid) || place_meeting(x + _dir, y, oTrouser)) break;
            var _rider = instance_place(x, y - 1, oTrouser);
            x += _dir;
            // anyone standing on the block gets a ride
            if (_rider != noone) {
                with (_rider) tm_move_x(_dir);
            }
        }
        _dir = sign(_dy);
        repeat (abs(_dy)) {
            if (y + _dir < 0 || y + _dir > oGame.level_h - CELL) break;
            if (place_meeting(x, y + _dir, oSolid)) break;
            var _rider = instance_place(x, y - 1, oTrouser);
            if (_dir < 0 && _rider != noone) {
                // going up: lift Trouser first, and stop if there is no room
                var _ok = true;
                with (_rider) _ok = tm_move_y(-1);
                if (!_ok) break;
            }
            if (place_meeting(x, y + _dir, oTrouser)) break;
            y += _dir;
            if (_dir > 0 && _rider != noone) {
                with (_rider) tm_move_y(1);
            }
        }
    }
}
