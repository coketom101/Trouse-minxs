// Building while you play! Every level can hand Trouser and Minx a small kit of pieces.
// Press Build, the action stops, place your pieces, then carry on.
// kit is a list of numbers, one for each letter in KIT_LETTERS.

/// "31000" becomes [3, 1, 0, 0, 0].
function tm_kit_from_text(_text) {
    var _kit = [];
    var _digits = string_digits(_text);
    for (var _i = 0; _i < string_length(KIT_LETTERS); _i++) {
        var _d = string_char_at(_digits, _i + 1);
        _kit[_i] = _d == "" ? 0 : real(_d);
    }
    return _kit;
}

function tm_kit_to_text(_kit) {
    var _out = "";
    for (var _i = 0; _i < array_length(_kit); _i++) _out += string(_kit[_i]);
    return _out;
}

function tm_kit_count(_kit) {
    var _n = 0;
    for (var _i = 0; _i < array_length(_kit); _i++) _n += _kit[_i];
    return _n;
}

/// Start building. Everything else waits.
function tm_build_open() {
    oGame.state = "build";
    oGame.look = 0;
    oGame.look_y = 0;
    oGame.fresh = [];
    // pick up the first piece we still have
    if (oGame.kit_left[oGame.kit_tool] == 0) {
        for (var _i = array_length(oGame.kit_left) - 1; _i >= 0; _i--) {
            if (oGame.kit_left[_i] > 0) oGame.kit_tool = _i;
        }
    }
    tm_sound(sndClick);
}

function tm_build_close() {
    oGame.state = "play";
    oGame.look = 0;
    oGame.look_y = 0;
    oGame.fresh = [];
    tm_sound(sndClick);
}

/// Is there room for this piece here? Gives back "" if it fits, or the reason if not.
function tm_build_check(_c, _r, _ch) {
    var _lv = oGame.level;
    if (_c < 0 || _r < 0 || _c >= _lv.cols || _r >= _lv.rows) return "That is outside the level";
    var _x = _c * CELL;
    var _y = _r * CELL;
    var _x2 = _x + CELL - 1;
    var _y2 = _y + CELL - 1;
    // flags, treasure, portals and springs keep their own square
    if (string_pos(_lv.grid[_r][_c], "CXT*LMNO") > 0) return "Something is already there";
    if (collision_rectangle(_x, _y, _x2, _y2, oSolid, false, true) != noone) return "Something is already there";
    if (collision_rectangle(_x, _y, _x2, _y2, oThin, false, true) != noone) return "Something is already there";
    if (collision_rectangle(_x, _y, _x2, _y2, oSpring, false, true) != noone) return "Something is already there";
    if (collision_rectangle(_x, _y, _x2, _y2, oSpike, false, true) != noone) return "Too spiky!";
    if (collision_rectangle(_x, _y, _x2, _y2, oTrouser, false, true) != noone) return "Trouser is in the way";
    if (collision_rectangle(_x, _y, _x2, _y2, oEnemy, false, true) != noone) return "Someone is in the way";
    if (_ch == "T") {
        var _under = _y + CELL + 4;
        if (!position_meeting(_x + CELL / 2, _under, oSolid) && !position_meeting(_x + CELL / 2, _under, oThin)) return "A spring needs something to stand on";
    }
    return "";
}

/// Put a piece from the kit into the level.
function tm_build_place(_c, _r) {
    var _g = instance_find(oGame, 0);
    var _ch = string_char_at(KIT_LETTERS, _g.kit_tool + 1);
    if (_g.kit_left[_g.kit_tool] <= 0) { tm_say("None of those left"); return false; }
    var _why = tm_build_check(_c, _r, _ch);
    if (_why != "") { tm_say(_why); return false; }
    var _i = tm_spawn(_g.level, _c, _r, _ch);
    if (_ch == "G") _i.image_index = 15;     // a block on its own, with all its edges
    _g.kit_left[_g.kit_tool] -= 1;
    var _piece = { c : _c, r : _r, tool : _g.kit_tool, inst : _i };
    array_push(_g.fresh, _piece);
    array_push(_g.placed, _piece);
    tm_puff((_c + 0.5) * CELL, (_r + 0.5) * CELL, make_colour_rgb(200, 170, 255), 8);
    tm_sound(sndMagic);
    return true;
}

/// Take back a piece placed since Build was pressed. Gives back false if there is none here.
function tm_build_take(_c, _r) {
    var _g = instance_find(oGame, 0);
    for (var _i = 0; _i < array_length(_g.fresh); _i++) {
        var _p = _g.fresh[_i];
        if (_p.c == _c && _p.r == _r) {
            _g.kit_left[_p.tool] += 1;
            instance_destroy(_p.inst);
            array_delete(_g.fresh, _i, 1);
            for (var _j = array_length(_g.placed) - 1; _j >= 0; _j--) {
                if (_g.placed[_j].c == _c && _g.placed[_j].r == _r) array_delete(_g.placed, _j, 1);
            }
            tm_sound(sndErase);
            return true;
        }
    }
    return false;
}

/// After a fall, every piece goes back in the kit for another try.
function tm_build_reset() {
    var _g = instance_find(oGame, 0);
    for (var _i = 0; _i < array_length(_g.placed); _i++) {
        if (instance_exists(_g.placed[_i].inst)) instance_destroy(_g.placed[_i].inst);
        _g.kit_left[_g.placed[_i].tool] += 1;
    }
    _g.placed = [];
}

/// The see-through plan drawn over the level, and the kit along the bottom.
function tm_draw_build() {
    var _g = instance_find(oGame, 0);
    var _teal = make_colour_rgb(20, 170, 165);
    var _orange = make_colour_rgb(255, 122, 66);
    var _paper = make_colour_rgb(72, 56, 118);
    draw_set_alpha(0.32);
    draw_set_colour(make_colour_rgb(38, 60, 170));
    draw_rectangle(0, 0, VIEW_W, VIEW_H, false);
    draw_set_alpha(0.28);
    draw_set_colour(c_white);
    for (var _x = -(_g.view_x mod CELL); _x <= VIEW_W; _x += CELL) draw_line(_x, 0, _x, VIEW_H);
    for (var _y = -(_g.view_y mod CELL); _y <= VIEW_H; _y += CELL) draw_line(0, _y, VIEW_W, _y);
    draw_set_alpha(1);

    // the piece in our hand, green if it fits and red if it does not
    var _c = floor((global.gui_x + _g.view_x) / CELL);
    var _r = floor((global.gui_y + _g.view_y) / CELL);
    var _on_side = (global.gui_x < 70 && global.gui_y > 280 && global.gui_y < 390) || (global.gui_x > VIEW_W - 70 && global.gui_y > 180 && global.gui_y < 490);
    var _on_plan = global.gui_y > 84 && global.gui_y < 590 && !_on_side;
    var _ch = string_char_at(KIT_LETTERS, _g.kit_tool + 1);
    var _mine = false;   // is this one we just put down?
    for (var _i = 0; _i < array_length(_g.fresh); _i++) if (_g.fresh[_i].c == _c && _g.fresh[_i].r == _r) _mine = true;
    if (_on_plan && !_mine && (!global.touch_on || global.hand_down)) {
        var _fits = _g.kit_left[_g.kit_tool] > 0 && tm_build_check(_c, _r, _ch) == "";
        var _sx = _c * CELL - _g.view_x;
        var _sy = _r * CELL - _g.view_y;
        draw_set_alpha(0.4);
        draw_set_colour(_fits ? c_lime : c_red);
        draw_rectangle(_sx, _sy, _sx + CELL, _sy + CELL, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        var _spr = tm_letter_sprite(_ch);
        if (_fits) tm_sprite(_spr, tm_kit_frame(_ch), _sx + tm_origin_x(_spr) - tm_pad_x(_spr), _sy + tm_origin_y(_spr) - tm_pad_y(_spr), 1, 1, 0, c_white, 0.75);
    }
    if (_on_plan && global.click) {
        global.click = false;
        if (!tm_build_take(_c, _r)) tm_build_place(_c, _r);
    }

    // look a little further along
    tm_sprite(sPad, 0, 38, 336, 0.42, 0.42, 0, c_white, 0.85);
    tm_sprite(sPad, 1, VIEW_W - 38, 336, 0.42, 0.42, 0, c_white, 0.85);
    tm_sprite(sPad, 1, VIEW_W - 38, 232, 0.42, 0.42, 90, c_white, 0.85);
    tm_sprite(sPad, 1, VIEW_W - 38, 440, 0.42, 0.42, 270, c_white, 0.85);

    // the kit
    draw_set_colour(make_colour_rgb(36, 25, 68));
    draw_rectangle(0, 602, VIEW_W, VIEW_H, false);
    draw_set_colour(c_white);
    tm_text(28, 640, "Your kit", 0.6, c_white, 0);
    var _tx = 210;
    for (var _i = 0; _i < array_length(_g.kit_left); _i++) {
        if (_g.level.kit[_i] == 0) continue;
        var _k = string_char_at(KIT_LETTERS, _i + 1);
        var _s = tm_letter_sprite(_k);
        tm_box(_tx, 616, 130, 88, _i == _g.kit_tool ? _orange : _paper);
        var _zoom = 54 / max(tm_wide(_s), tm_tall(_s));
        tm_sprite(_s, tm_kit_frame(_k), _tx + 42 + (tm_origin_x(_s) - tm_wide(_s) / 2) * _zoom, 660 + (tm_origin_y(_s) - tm_tall(_s) / 2) * _zoom,
            _zoom, _zoom, 0, c_white, _g.kit_left[_i] > 0 ? 1 : 0.3);
        tm_text(_tx + 94, 642, "x" + string(_g.kit_left[_i]), 0.6, c_white, 1);
        if (global.click && tm_mouse_in(_tx, 616, 130, 88)) {
            global.click = false;
            _g.kit_tool = _i;
            tm_sound(sndClick);
        }
        _tx += 142;
    }
    if (tm_button(1040, 624, 210, 66, "Carry on", _teal)) tm_build_close();
    if (global.message_t <= 0 && array_length(_g.fresh) == 0) {
        tm_pill(300, 84, 680, 52);
        tm_text(640, 95, "Tap a square to place a piece. Tap it again to take it back.", 0.46, c_white, 1);
    }
}

/// Which frame shows this kit piece best.
function tm_kit_frame(_ch) {
    if (_ch == "G") return 15;
    if (_ch == "H") return 3;
    if (_ch == "V") return 1;
    return 0;
}
