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
        draw_sprite_part_ext(sFont, 0, (_n mod 16) * 48, (_n div 16) * 56, 48, 56, _x - 8 * _size, _y, _size, _size, _colour, 1);
        _x += global.font_widths[_n] * _size;
    }
}

/// Text with a dark shadow, for writing on top of the level.
function tm_text_bold(_x, _y, _text, _size, _colour, _align) {
    var _ink = make_colour_rgb(43, 33, 64);
    tm_text(_x + 2, _y + 3, _text, _size, _ink, _align);
    tm_text(_x - 2, _y, _text, _size, _ink, _align);
    tm_text(_x + 2, _y - 1, _text, _size, _ink, _align);
    tm_text(_x, _y, _text, _size, _colour, _align);
}

function tm_box(_x, _y, _w, _h, _fill, _line) {
    draw_set_colour(_line);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 24, 24, false);
    draw_set_colour(_fill);
    draw_roundrect_ext(_x + 4, _y + 4, _x + _w - 4, _y + _h - 4, 18, 18, false);
    draw_set_colour(c_white);
}

function tm_mouse_in(_x, _y, _w, _h) {
    var _mx = global.gui_x;
    var _my = global.gui_y;
    return _mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h;
}

/// Draws a button. Gives back true when it is clicked.
function tm_button(_x, _y, _w, _h, _label, _colour) {
    var _over = tm_mouse_in(_x, _y, _w, _h);
    var _ink = make_colour_rgb(43, 33, 64);
    tm_box(_x, _y + 5, _w, _h, _ink, _ink);
    tm_box(_x, _y, _w, _h, _over ? merge_colour(_colour, c_white, 0.3) : _colour, _ink);
    var _size = min(_h / 90, (_w - 20) / max(1, tm_text_width(_label, 1)));
    tm_text(_x + _w / 2, _y + _h / 2 - 28 * _size, _label, _size, c_white, 1);
    if (_over && global.click) {
        global.click = false;
        tm_sound(sndClick);
        return true;
    }
    return false;
}

/// Sky and two rows of hills that slide past at different speeds.
function tm_backdrop(_theme, _scroll) {
    draw_sprite(sSky, _theme, 0, 0);
    var _far = -((_scroll * 0.15) mod 1280);
    var _near = -((_scroll * 0.35) mod 1280);
    if (_far > 0) _far -= 1280;
    if (_near > 0) _near -= 1280;
    draw_sprite(sHillsFar, _theme, _far, 260);
    draw_sprite(sHillsFar, _theme, _far + 1280, 260);
    draw_sprite(sHillsNear, _theme, _near, 400);
    draw_sprite(sHillsNear, _theme, _near + 1280, 400);
}

/// The little message set by tm_say().
function tm_draw_message() {
    if (global.message_t <= 0) return;
    var _w = tm_text_width(global.message, 0.5) + 48;
    tm_box(640 - _w / 2, 84, _w, 52, make_colour_rgb(43, 33, 64), c_white);
    tm_text(640, 96, global.message, 0.5, c_white, 1);
}
