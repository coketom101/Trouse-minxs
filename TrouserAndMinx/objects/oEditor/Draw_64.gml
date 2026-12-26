var _ink = make_colour_rgb(43, 33, 64);
var _paper = make_colour_rgb(255, 250, 240);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);
var _grey = make_colour_rgb(120, 125, 150);
var _mx = global.gui_x;
var _my = global.gui_y;

// ---- the level ----
tm_backdrop(level.theme, scroll * CELL);
var _zoom = size / CELL;
var _first = floor(scroll);
var _last = min(level.cols - 1, ceil(scroll + seen));
matrix_set(matrix_world, matrix_build(-round(scroll * size), top, 0, 0, 0, 0, _zoom, _zoom, 1));
for (var _r = 0; _r < level.rows; _r++) {
    for (var _c = _first; _c <= _last; _c++) {
        tm_draw_cell(level, _c, _r, _c * CELL, _r * CELL, global.theme_tint[level.theme]);
    }
}
matrix_set(matrix_world, matrix_build_identity());

// ---- grid lines ----
draw_set_colour(c_white);
draw_set_alpha(0.25);
for (var _c = _first; _c <= _last + 1; _c++) draw_line(round((_c - scroll) * size), top, round((_c - scroll) * size), top + grid_h);
for (var _r = 0; _r <= level.rows; _r++) draw_line(0, round(top + _r * size), VIEW_W, round(top + _r * size));
draw_set_alpha(1);

// ---- the square under the mouse ----
if (panel == "" && _my >= top && _my < top + grid_h) {
    var _hx = (floor(_mx / size + scroll) - scroll) * size;
    var _hy = top + floor((_my - top) / size) * size;
    draw_rectangle(_hx, _hy, _hx + size, _hy + size, true);
    draw_rectangle(_hx + 1, _hy + 1, _hx + size - 1, _hy + size - 1, true);
}

// ---- scroll arrows ----
if (scroll > 0) draw_sprite_ext(sPad, 0, 34, 336, 0.42, 0.42, 0, c_white, 0.85);
if (scroll < level.cols - seen) draw_sprite_ext(sPad, 1, VIEW_W - 34, 336, 0.42, 0.42, 0, c_white, 0.85);

// ---- toolbox ----
draw_set_colour(_ink);
draw_rectangle(0, 600, VIEW_W, VIEW_H, false);
draw_rectangle(0, 0, VIEW_W, top, false);
draw_set_colour(c_white);
var _hint = tool_names[tool];
var _count = array_length(tools);
for (var _i = 0; _i < _count; _i++) {
    var _x = 12 + _i * 66;
    var _over = tm_mouse_in(_x, 646, 62, 62);
    tm_box(_x, 646, 62, 62, _i == tool ? _orange : (_over ? c_white : _paper), _i == tool ? c_white : _ink);
    var _spr = tm_letter_sprite(tools[_i]);
    if (_spr == -1) {
        draw_sprite_ext(sRubber, 0, _x + 31, 677, 1, 1, 0, c_white, 1);
    } else {
        var _s = 44 / max(sprite_get_width(_spr), sprite_get_height(_spr));
        var _f = _spr == sGround ? 15 : 0;
        draw_sprite_ext(_spr, _f, _x + 31 + (sprite_get_xoffset(_spr) - sprite_get_width(_spr) / 2) * _s,
            677 + (sprite_get_yoffset(_spr) - sprite_get_height(_spr) / 2) * _s, _s, _s, 0, c_white, 1);
    }
    if (_over && panel == "") {
        _hint = tool_names[_i];
        if (global.click) {
            global.click = false;
            tool = _i;
            tm_sound(sndClick);
        }
    }
}
tm_text(20, 606, _hint, 0.5, c_white, 0);
tm_text(1260, 608, global.touch_on ? "Hold the side arrows to look along" : "Arrow keys or mouse wheel: look along", 0.4, make_colour_rgb(190, 180, 220), 2);

// ---- top bar (switched off while a panel is open) ----
var _busy = panel != "";
if (_busy) {
    var _saved_click = global.click;
    global.click = false;
}
if (tm_button(10, 8, 290, 50, level.title + (changed ? " *" : ""), _violet)) {
    panel = "name";
    keyboard_string = level.title;
    keyboard_virtual_show(kbv_type_default, kbv_returnkey_done, kbv_autocapitalize_words, false);   // phones only
}
if (tm_button(320, 8, 120, 50, "Undo", _grey)) undo();
if (tm_button(455, 8, 120, 50, "Rules", _grey)) { remember(); panel = "rules"; }
if (tm_button(590, 8, 120, 50, "Share", _grey)) panel = "share";
if (tm_button(725, 8, 120, 50, "Save", _teal)) { save(); tm_say("Saved!"); }
if (tm_button(860, 8, 230, 50, "Play it!", _orange)) {
    save();
    global.play_mode = "test";
    global.level = level;
    room_goto(rmPlay);
}
if (tm_button(1110, 8, 160, 50, "Leave", _grey)) panel = "leave";
if (_busy) global.click = _saved_click;

// ---- panels ----
if (panel != "") {
    draw_set_colour(c_black);
    draw_set_alpha(0.5);
    draw_rectangle(0, 0, VIEW_W, VIEW_H, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
if (panel == "name") {
    tm_box(340, 90, 600, 240, _paper, _ink);
    tm_text(640, 104, "Type a name", 0.6, _ink, 1);
    tm_text(640, 160, level.title + ((current_time div 400) mod 2 == 0 ? "_" : " "), 0.9, _violet, 1);
    if (tm_button(540, 240, 200, 64, "Done", _teal)) name_done();
}
if (panel == "leave") {
    tm_box(340, 200, 600, 320, _paper, _ink);
    tm_text(640, 225, changed ? "Save before you go?" : "Stop building?", 0.8, _ink, 1);
    if (tm_button(400, 310, 480, 70, changed ? "Save and leave" : "Leave", _teal)) {
        if (changed) save();
        room_goto(rmLevels);
    }
    if (tm_button(400, 410, 230, 70, "Keep building", _orange)) panel = "";
    if (changed && tm_button(650, 410, 230, 70, "Don't save", _grey)) room_goto(rmLevels);
}
if (panel == "share") {
    tm_box(290, 170, 700, 380, _paper, _ink);
    tm_text(640, 190, "Share your level", 0.9, _ink, 1);
    tm_text(640, 260, "Copy the code and send it to a friend.", 0.5, _ink, 1);
    tm_text(640, 290, "Paste a friend's code to play their level.", 0.5, _ink, 1);
    if (tm_button(340, 350, 280, 70, "Copy code", _teal)) {
        clipboard_set_text(tm_level_to_text(level));
        tm_say("Copied! Now paste it to a friend.");
        panel = "";
    }
    if (tm_button(660, 350, 280, 70, "Paste code", _orange)) {
        var _new = clipboard_has_text() ? tm_level_from_text(clipboard_get_text()) : undefined;
        if (is_undefined(_new)) {
            tm_say("That does not look like a level code");
        } else {
            remember();
            _new.beaten = false;
            level = _new;
            global.level = level;
            changed = true;
            scroll = 0;
            tm_say("Level pasted! Undo brings yours back.");
        }
        panel = "";
    }
    if (tm_button(500, 450, 280, 70, "Close", _grey)) panel = "";
}
if (panel == "rules") {
    // each rule shows the line of code it changes
    tm_box(190, 84, 900, 540, _paper, _ink);
    tm_text(640, 96, "Change the rules", 0.8, _ink, 1);
    var _names = ["Look", "Run speed", "Jump power", "Gravity", "Magic blocks", "Stars to throw", "Level length"];
    var _codes = [
        "theme = " + string(level.theme) + ";  // " + global.theme_names[level.theme],
        "run_speed = " + string(level.run_speed) + ";",
        "jump_power = " + string(level.jump_power) + ";",
        "pull_down = " + string_format(level.pull_down, 1, 1) + ";",
        "magic = " + string(level.magic) + ";",
        "stars = " + string(level.stars) + ";",
        "cols = " + string(level.cols) + ";"
    ];
    for (var _i = 0; _i < 7; _i++) {
        var _y = 160 + _i * 54;
        tm_text(230, _y + 4, _names[_i], 0.6, _ink, 0);
        tm_text(480, _y + 8, _codes[_i], 0.5, _violet, 0);
        var _add = 0;
        if (tm_button(930, _y, 56, 42, "-", _orange)) _add = -1;
        if (tm_button(1000, _y, 56, 42, "+", _teal)) _add = 1;
        if (_add != 0) {
            changed = true;
            level.beaten = false;
            switch (_i) {
                case 0: level.theme = (level.theme + _add + 4) mod 4; break;
                case 1: level.run_speed = clamp(level.run_speed + _add, 3, 12); break;
                case 2: level.jump_power = clamp(level.jump_power + _add, 10, 26); break;
                case 3: level.pull_down = clamp(round(level.pull_down * 10) + _add, 3, 15) / 10; break;
                case 4: level.magic = clamp(level.magic + _add, 0, 20); break;
                case 5: level.stars = clamp(level.stars + _add, 0, 50); break;
                case 6: resize(level.cols + _add * 5); break;
            }
        }
    }
    if (tm_button(500, 550, 280, 60, "Done", _teal)) panel = "";
}
tm_draw_message();
