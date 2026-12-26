tm_backdrop(1, scroll);
tm_vignette();
var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);
var _grey = make_colour_rgb(120, 125, 150);

if (global.play_mode == "story") {
    tm_text_bold(640, 22, "Pick a level", 1.1, c_white, 1);
    var _total = array_length(global.story);
    for (var _i = page * 8; _i < min(_total, page * 8 + 8); _i++) {
        var _x = 60 + (_i mod 4) * 295;
        var _y = 116 + ((_i mod 8) div 4) * 246;
        var _open = _i <= global.unlocked;
        var _lv = global.story[_i];
        var _over = _open && tm_mouse_in(_x, _y, 275, 224) && !global.touch_on;
        tm_box(_x, _y, 275, 224, _over ? make_colour_rgb(255, 236, 190) : c_white);
        tm_level_picture(_lv, _x + 10, _y + 10, 255, 128);
        if (!_open) {
            draw_set_alpha(0.6);
            draw_set_colour(make_colour_rgb(28, 18, 56));
            draw_rectangle(_x + 10, _y + 10, _x + 264, _y + 137, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            tm_sprite(sLock, 0, _x + 137, _y + 74, 1, 1, 0, c_white, 1);
        }
        tm_text(_x + 16, _y + 146, string(_i + 1), 0.68, _open ? _orange : _grey, 0);
        var _in = _i >= 9 ? 62 : 44;
        tm_text(_x + _in, _y + 149, _lv.title, min(0.52, (262 - _in) / tm_text_width(_lv.title, 1)), _ink, 0);
        if (_open) {
            tm_star_row(_x + 68, _y + 198, global.best_stars[_i], 0.72);
            if (global.best_time[_i] > 0) tm_text(_x + 258, _y + 187, tm_time(global.best_time[_i]), 0.42, _violet, 2);
        }
        if (global.click && tm_mouse_in(_x, _y, 275, 224)) {
            global.click = false;
            tm_sound(sndClick);
            if (_open) {
                global.story_num = _i;
                global.level = _lv;
                tm_go(rmPlay);
            } else {
                tm_say("Finish the level before this one first!");
            }
        }
    }
    if (page > 0 && tm_button(860, 640, 180, 58, "Levels 1-8", _teal)) page = 0;
    if (page == 0 && _total > 8 && tm_button(1055, 640, 170, 58, "More levels", _teal)) page = 1;
} else {
    tm_text_bold(640, 28, "My levels", 1.1, c_white, 1);
    for (var _i = 0; _i < MY_SLOTS; _i++) {
        var _x = 60 + (_i mod 4) * 295;
        var _y = 120 + (_i div 4) * 245;
        var _lv = mine[_i];
        tm_box(_x, _y, 275, 220, c_white);
        if (is_undefined(_lv)) {
            tm_text(_x + 137, _y + 40, "Empty", 0.6, _grey, 1);
            if (tm_button(_x + 40, _y + 110, 195, 60, "New", _orange)) {
                global.edit_slot = _i;
                global.level = tm_level_blank("My level " + string(_i + 1));
                tm_go(rmEditor);
            }
        } else {
            tm_level_picture(_lv, _x + 10, _y + 10, 255, 112);
            tm_text(_x + (_lv.beaten ? 122 : 137), _y + 126, _lv.title, min(0.45, 200 / max(1, tm_text_width(_lv.title, 1))), _ink, 1);
            if (_lv.beaten) tm_sprite(sStar, 0, _x + 246, _y + 138, 0.75, 0.75, 0, c_white, 1);   // finished!
            if (wipe == _i) {
                tm_pill(_x + 30, _y + 44, 215, 44);
                tm_text(_x + 137, _y + 53, "Delete for ever?", 0.45, c_white, 1);
                if (tm_button(_x + 18, _y + 158, 110, 50, "Yes", make_colour_rgb(225, 60, 80))) {
                    file_delete(tm_slot_file(_i));
                    mine[_i] = undefined;
                    wipe = -1;
                }
                if (tm_button(_x + 145, _y + 158, 110, 50, "No", _teal)) wipe = -1;
            } else {
                if (tm_button(_x + 14, _y + 158, 80, 50, "Play", _teal)) {
                    global.edit_slot = _i;
                    global.level = _lv;
                    tm_go(rmPlay);
                }
                if (tm_button(_x + 101, _y + 158, 80, 50, "Edit", _orange)) {
                    global.edit_slot = _i;
                    global.level = _lv;
                    tm_go(rmEditor);
                }
                if (tm_button(_x + 188, _y + 158, 72, 50, "Bin", _grey)) wipe = _i;
            }
        }
    }
}
if (tm_button(60, 640, 180, 58, "Back", _violet)) tm_go(rmTitle);
tm_draw_message();
