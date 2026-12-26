// Words, buttons and boxes. Call these from a Draw GUI event.

/// How wide would this text be?
function tm_text_width(_text, _size) {
    var _w = 0;
    var _len = string_length(_text);
    for (var _i = 1; _i <= _len; _i++) {
        var _n = clamp(ord(string_char_at(_text, _i)) - 32, 0, 94);
        _w += global.font_widths[_n];
    }
    return _w * _size;
}

/// Draw text using our own letters in sFont. _align: 0 left, 1 centre, 2 right.
function tm_text(_x, _y, _text, _size, _colour, _align) {
    _x -= tm_text_width(_text, _size) * _align / 2;
    var _len = string_length(_text);
    for (var _i = 1; _i <= _len; _i++) {
        var _n = clamp(ord(string_char_at(_text, _i)) - 32, 0, 94);
        draw_sprite_part_ext(sFont, 0, (_n mod 16) * 96, (_n div 16) * 112, 96, 112, _x - 8 * _size, _y, _size * ART, _size * ART, _colour, 1);
        _x += global.font_widths[_n] * _size;
    }
}

/// Text with a dark shadow, for writing on top of the level.
function tm_text_bold(_x, _y, _text, _size, _colour, _align) {
    var _ink = make_colour_rgb(43, 33, 64);
    tm_text(_x, _y + 3, _text, _size, _ink, _align);
    tm_text(_x, _y, _text, _size, _colour, _align);
}

/// Stretch a picture to any size without squashing its round corners.
/// _corner is how big the corners are in the picture file, in pixels.
function tm_nine(_spr, _corner, _x, _y, _w, _h, _colour, _alpha) {
    var _size = sprite_get_width(_spr);
    var _mid = _size - _corner * 2;
    var _c = min(_corner * ART, _w / 2, _h / 2);      // corner size on the screen
    var _cs = _c / _corner;
    var _sw = (_w - _c * 2) / _mid;
    var _sh = (_h - _c * 2) / _mid;
    var _far = _size - _corner;
    draw_sprite_part_ext(_spr, 0, 0, 0, _corner, _corner, _x, _y, _cs, _cs, _colour, _alpha);
    draw_sprite_part_ext(_spr, 0, _far, 0, _corner, _corner, _x + _w - _c, _y, _cs, _cs, _colour, _alpha);
    draw_sprite_part_ext(_spr, 0, 0, _far, _corner, _corner, _x, _y + _h - _c, _cs, _cs, _colour, _alpha);
    draw_sprite_part_ext(_spr, 0, _far, _far, _corner, _corner, _x + _w - _c, _y + _h - _c, _cs, _cs, _colour, _alpha);
    if (_sw > 0) {
        draw_sprite_part_ext(_spr, 0, _corner, 0, _mid, _corner, _x + _c, _y, _sw, _cs, _colour, _alpha);
        draw_sprite_part_ext(_spr, 0, _corner, _far, _mid, _corner, _x + _c, _y + _h - _c, _sw, _cs, _colour, _alpha);
    }
    if (_sh > 0) {
        draw_sprite_part_ext(_spr, 0, 0, _corner, _corner, _mid, _x, _y + _c, _cs, _sh, _colour, _alpha);
        draw_sprite_part_ext(_spr, 0, _far, _corner, _corner, _mid, _x + _w - _c, _y + _c, _cs, _sh, _colour, _alpha);
    }
    if (_sw > 0 && _sh > 0) draw_sprite_part_ext(_spr, 0, _corner, _corner, _mid, _mid, _x + _c, _y + _c, _sw, _sh, _colour, _alpha);
}

/// A panel with a soft shadow.
function tm_box(_x, _y, _w, _h, _fill) {
    tm_nine(sPanel, 64, _x - 6, _y - 5, _w + 12, _h + 16, _fill, 1);
}

/// A dark see-through strip, used behind the counters.
function tm_pill(_x, _y, _w, _h) {
    tm_nine(sPill, 62, _x, _y, _w, _h, c_white, 1);
}

function tm_mouse_in(_x, _y, _w, _h) {
    var _mx = global.gui_x;
    var _my = global.gui_y;
    return _mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h;
}

/// Draws a button. Gives back true when it is clicked.
function tm_button(_x, _y, _w, _h, _label, _colour) {
    var _over = tm_mouse_in(_x, _y, _w, _h) && (!global.touch_on || global.hand_down);
    var _down = _over && global.hand_down;
    if (_down) _y += 2;
    tm_nine(sButton, 44, _x - 2, _y - 2, _w + 4, _h + 10, _over ? merge_colour(_colour, c_white, 0.22) : _colour, 1);
    var _size = min(_h / 84, 0.85, (_w - 20) / max(1, tm_text_width(_label, 1)));
    var _dark = merge_colour(_colour, make_colour_rgb(20, 10, 45), 0.55);
    tm_text(_x + _w / 2, _y + _h / 2 - 27 * _size + 2, _label, _size, _dark, 1);
    tm_text(_x + _w / 2, _y + _h / 2 - 27 * _size, _label, _size, c_white, 1);
    if (_over && global.click) {
        global.click = false;
        tm_sound(sndClick);
        return true;
    }
    return false;
}

/// Sky, mountains, woods and hills. Nearer rows slide past faster, which makes it look deep.
function tm_backdrop(_theme, _scroll) {
    draw_sprite(sSky, _theme, 0, 0);
    tm_backdrop_row(sHillsFar, _theme, _scroll * 0.08, 250);
    tm_backdrop_row(sHillsMid, _theme, _scroll * 0.2, 248);
    draw_sprite_ext(sMist, _theme, 0, 380, 20, 1, 0, c_white, 0.7);
    tm_backdrop_row(sHillsNear, _theme, _scroll * 0.38, 348);
}

function tm_backdrop_row(_spr, _theme, _scroll, _y) {
    var _x = -(_scroll mod 1280);
    if (_x > 0) _x -= 1280;
    draw_sprite(_spr, _theme, _x, _y);
    draw_sprite(_spr, _theme, _x + 1280, _y);
}

/// Darken the corners of the screen a little, like a camera lens.
function tm_vignette() {
    draw_sprite_ext(sVignette, 0, 0, 0, 2, 2, 0, c_white, 1);
}

/// Draw a double-detail picture at its proper size.
function tm_sprite(_spr, _frame, _x, _y, _xs, _ys, _turn, _colour, _alpha) {
    draw_sprite_ext(_spr, _frame, _x, _y, _xs * ART, _ys * ART, _turn, _colour, _alpha);
}

/// Make an object, shrunk to match its double-detail picture.
function tm_make(_x, _y, _depth, _obj) {
    var _i = instance_create_depth(_x, _y, _depth, _obj);
    _i.image_xscale = ART;
    _i.image_yscale = ART;
    return _i;
}

function tm_wide(_spr)     { return sprite_get_width(_spr) * ART; }
function tm_tall(_spr)     { return sprite_get_height(_spr) * ART; }
function tm_origin_x(_spr) { return sprite_get_xoffset(_spr) * ART; }
function tm_origin_y(_spr) { return sprite_get_yoffset(_spr) * ART; }

/// A tiny picture of a level, for the menus.
function tm_level_picture(_lv, _x, _y, _w, _h) {
    var _zoom = _h / (_lv.rows * CELL);
    var _show = min(_lv.cols, floor(_w / (CELL * _zoom)));
    draw_sprite_part_ext(sSky, _lv.theme, 200, 100, 1000, 1000 * _h / _w, _x, _y, _w / 1000, _w / 1000, c_white, 1);
    matrix_set(matrix_world, matrix_build(_x, _y, 0, 0, 0, 0, _zoom, _zoom, 1));
    for (var _r = 0; _r < _lv.rows; _r++) {
        for (var _c = 0; _c < _show; _c++) tm_draw_cell(_lv, _c, _r, _c * CELL, _r * CELL, global.theme_tint[_lv.theme]);
    }
    matrix_set(matrix_world, matrix_build_identity());
}

/// One counter: a picture and a number on a dark strip. Gives back how much room it took.
function tm_counter(_x, _spr, _scale, _text) {
    var _w = 78 + tm_text_width(_text, 0.62);
    tm_pill(_x, 18, _w, 52);
    var _ox = tm_origin_x(_spr) - tm_wide(_spr) / 2;
    var _oy = tm_origin_y(_spr) - tm_tall(_spr) / 2;
    tm_sprite(_spr, 0, _x + 32 + _ox * _scale, 44 + _oy * _scale, _scale, _scale, 0, c_white, 1);
    tm_text(_x + 60, 27, _text, 0.62, c_white, 0);
    return _w + 12;
}

/// Frames into minutes and seconds, like 1:05.2
function tm_time(_frames) {
    var _tenths = floor(_frames / 6);
    var _secs = (_tenths div 10) mod 60;
    return string(_tenths div 600) + (_secs < 10 ? ":0" : ":") + string(_secs) + "." + string(_tenths mod 10);
}

/// A row of three stars, with the first few lit up.
function tm_star_row(_x, _y, _lit, _scale) {
    for (var _i = 0; _i < 3; _i++) {
        var _on = _i < _lit;
        tm_sprite(sStar, 0, _x + (_i - 1) * 50 * _scale, _y, _scale, _scale, 0, _on ? c_white : make_colour_rgb(70, 60, 110), _on ? 1 : 0.35);
    }
}

/// Hints for the start of a level. They change to match a keyboard or a phone.
function tm_tip(_name) {
    var _touch = global.touch_on;
    switch (_name) {
        case "move":  return _touch ? "Run with the arrows, jump with the green button" : "Arrow keys to run, Space to jump";
        case "throw": return _touch ? "Orange button: throw a star" : "Press X to throw a star";
        case "dash":  return _touch ? "Jump, then tap the blue button to dash!" : "Jump, then press Shift to dash!";
        case "minx":  return _touch ? "Drag the blue blocks to build a path" : "Drag the blue blocks with the mouse";
        case "wall":  return "Push against a wall and jump to climb it!";
        case "ride":  return "Hop on and enjoy the ride. Cracked blocks fall!";
        case "magic": return _touch ? "Draw your own blocks with a finger" : "Hold the mouse button to draw blocks";
        case "build": return _touch ? "Tap Build to place your own pieces!" : "Click Build, or press B, to place your own pieces!";
        case "high":  return "Too high? Build something bouncy!";
        case "keys":  return "Find the key. Bump the surprise boxes!";
        case "cannon": return "Watch the cannons! A block makes a good shield.";
        case "bees":  return "Jump on bees to bounce, or dash right through!";
    }
    return "";
}

/// The little message set by tm_say().
function tm_draw_message() {
    if (global.message_t <= 0) return;
    var _w = tm_text_width(global.message, 0.5) + 48;
    tm_pill(640 - _w / 2, 84, _w, 52);
    tm_text(640, 95, global.message, 0.5, c_white, 1);
}
