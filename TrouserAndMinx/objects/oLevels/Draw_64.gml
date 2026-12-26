tm_backdrop(1, scroll);
var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);
var _grey = make_colour_rgb(120, 125, 150);

if (global.play_mode == "story") {
    tm_text_bold(640, 50, "Pick a level", 1.2, c_white, 1);
    var _total = array_length(global.story);
    for (var _i = 0; _i < _total; _i++) {
        var _x = 150 + (_i mod 3) * 340;
        var _y = 180 + (_i div 3) * 170;
        var _open = _i <= global.unlocked;
        if (tm_button(_x, _y, 300, 110, string(_i + 1) + ". " + global.story[_i].title, _open ? _teal : _grey)) {
            if (_open) {
                global.story_num = _i;
                global.level = global.story[_i];
                room_goto(rmPlay);
            } else {
                tm_say("Finish the level before this one first!");
            }
        }
    }
} else {
    tm_text_bold(640, 50, "My levels", 1.2, c_white, 1);
    for (var _i = 0; _i < MY_SLOTS; _i++) {
        var _x = 60 + (_i mod 4) * 295;
        var _y = 160 + (_i div 4) * 220;
        var _lv = mine[_i];
        tm_box(_x, _y, 275, 195, make_colour_rgb(255, 250, 240), _ink);
        if (is_undefined(_lv)) {
            tm_text(_x + 137, _y + 30, "Empty", 0.6, _grey, 1);
            if (tm_button(_x + 40, _y + 100, 195, 60, "New", _orange)) {
                global.edit_slot = _i;
                global.level = tm_level_blank("My level " + string(_i + 1));
                room_goto(rmEditor);
            }
        } else {
            tm_text(_x + 137, _y + 18, _lv.title, min(0.55, 240 / max(1, tm_text_width(_lv.title, 1))), _ink, 1);
            if (_lv.beaten) tm_text(_x + 137, _y + 58, "You beat it!", 0.4, _teal, 1);
            if (wipe == _i) {
                tm_text(_x + 137, _y + 84, "Delete for ever?", 0.4, _ink, 1);
                if (tm_button(_x + 18, _y + 125, 110, 50, "Yes", make_colour_rgb(225, 60, 80))) {
                    file_delete(tm_slot_file(_i));
                    mine[_i] = undefined;
                    wipe = -1;
                }
                if (tm_button(_x + 145, _y + 125, 110, 50, "No", _teal)) wipe = -1;
            } else {
                if (tm_button(_x + 14, _y + 125, 80, 50, "Play", _teal)) {
                    global.edit_slot = _i;
                    global.level = _lv;
                    room_goto(rmPlay);
                }
                if (tm_button(_x + 101, _y + 125, 80, 50, "Edit", _orange)) {
                    global.edit_slot = _i;
                    global.level = _lv;
                    room_goto(rmEditor);
                }
                if (tm_button(_x + 188, _y + 125, 72, 50, "Bin", _grey)) wipe = _i;
            }
        }
    }
}
if (tm_button(40, 630, 180, 64, "Back", _violet)) room_goto(rmTitle);
tm_draw_message();
