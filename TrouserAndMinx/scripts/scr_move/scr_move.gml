// Moving things one pixel at a time, so nothing ever gets stuck inside a wall.

/// Is there something to stand on right under us?
function tm_on_floor() {
    if (place_meeting(x, y + 1, oSolid)) return true;
    // thin platforms only count when we are on top, not part-way through
    return place_meeting(x, y + 1, oThin) && !place_meeting(x, y, oThin);
}

/// Move sideways by whole pixels. Gives back false if we hit a wall.
function tm_move_x(_pixels) {
    var _dir = sign(_pixels);
    repeat (abs(_pixels)) {
        if (place_meeting(x + _dir, y, oSolid)) return false;
        x += _dir;
    }
    return true;
}

/// Move up or down by whole pixels. Gives back false if we hit something.
function tm_move_y(_pixels) {
    var _dir = sign(_pixels);
    repeat (abs(_pixels)) {
        if (_dir > 0) {
            if (tm_on_floor()) return false;
        } else {
            if (place_meeting(x, y - 1, oSolid)) return false;
        }
        y += _dir;
    }
    return true;
}

/// Throw out a few coloured sparks.
function tm_puff(_x, _y, _colour, _count) {
    repeat (_count) {
        var _p = instance_create_depth(_x, _y, -50, oPuff);
        _p.image_blend = _colour;
    }
}
