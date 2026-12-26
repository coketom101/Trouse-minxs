// ---- typing a name ----
if (panel == "name") {
    keyboard_string = string_copy(keyboard_string, 1, 20);
    level.title = keyboard_string;
    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape)) name_done();
    exit;
}
if (tm_key_back()) panel = (panel == "") ? "leave" : "";
if (panel != "") { painting = false; exit; }

// ---- looking along the level ----
var _ctrl = keyboard_check(vk_control);
if (!_ctrl) {
    if (keyboard_check(vk_right) || keyboard_check(ord("D"))) scroll += 0.5;
    if (keyboard_check(vk_left)  || keyboard_check(ord("A"))) scroll -= 0.5;
}
if (mouse_wheel_down()) scroll += 3;
if (mouse_wheel_up()) scroll -= 3;
scroll = clamp(scroll, 0, max(0, level.cols - seen));

if (_ctrl && keyboard_check_pressed(ord("Z"))) undo();
if (_ctrl && keyboard_check_pressed(ord("S"))) { save(); tm_say("Saved!"); }

// ---- drawing with the mouse ----
var _mx = global.gui_x;
var _my = global.gui_y;
var _on_arrow = _my > 280 && _my < 390 && (_mx < 64 || _mx > VIEW_W - 64);   // the scroll arrows
var _in_grid = _my >= top && _my < top + grid_h && !_on_arrow;
if (_on_arrow && global.hand_down && !painting) scroll = clamp(scroll + (_mx < 640 ? -0.4 : 0.4), 0, max(0, level.cols - seen));
var _c = floor(_mx / size + scroll);
var _r = floor((_my - top) / size);
var _left = global.hand_down;
var _right = mouse_check_button(mb_right);

if (_in_grid && (global.click || mouse_check_button_pressed(mb_right))) {
    remember();
    painting = true;
    last_c = _c;
    last_r = _r;
    tm_sound(_left ? sndPlace : sndErase);
}
if (!_left && !_right) painting = false;

if (painting && _in_grid) {
    var _ch = _right ? "." : tools[tool];
    // fill in every square between the last one and this one, so quick strokes have no gaps
    var _steps = max(abs(_c - last_c), abs(_r - last_r), 1);
    if (_ch == "P" || _ch == "X") {
        place(_c, _r, _ch);
    } else {
        for (var _i = 0; _i <= _steps; _i++) {
            place(round(lerp(last_c, _c, _i / _steps)), round(lerp(last_r, _r, _i / _steps)), _ch);
        }
    }
    last_c = _c;
    last_r = _r;
}
