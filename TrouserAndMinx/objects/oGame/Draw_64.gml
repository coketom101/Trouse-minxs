var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);

tm_vignette();

// hearts, stars, gems and magic along the top
var _x = 20;
_x += tm_counter(_x, sHeart, 1, string(hearts));
_x += tm_counter(_x, sStar, 1, string(stars));
if (gems_total > 0) _x += tm_counter(_x, sGem, 1, string(gems) + "/" + string(gems_total));
if (level.magic > 0) _x += tm_counter(_x, sMagic, 0.62, string(level.magic - instance_number(oMagic)));
if (keys > 0) _x += tm_counter(_x, sKey, 0.9, string(keys));
_x += tm_counter(_x, sClock, 1, tm_time(time));

if (state == "build") {
    tm_draw_build();
    tm_draw_message();
    exit;
}
if (state == "play") {
    tm_draw_pads();
    if (tm_kit_count(level.kit) > 0) {
        if (tm_button(1026, 18, 150, 54, "Build", tm_kit_count(kit_left) > 0 ? _orange : make_colour_rgb(120, 125, 150))) {
            tm_build_open();
            exit;
        }
    }
    if (tm_button(1192, 18, 66, 54, "II", _violet)) state = "paused";
    tm_draw_message();
    exit;
}

// one box for paused, won and lost
draw_set_alpha(0.45);
draw_set_colour(make_colour_rgb(28, 18, 56));
draw_rectangle(0, 0, VIEW_W, VIEW_H, false);
draw_set_alpha(1);
draw_set_colour(c_white);
var _won = state == "won";
tm_box(400, _won ? 60 : 140, 480, _won ? 590 : (state == "lost" ? 340 : 430), c_white);
var _title = "Paused";
if (_won) _title = "You did it!";
if (state == "lost") _title = "Out of hearts!";
tm_text(640, _won ? 84 : 180, _title, 1, _ink, 1);

var _y = 280;
if (_won) {
    // three stars: finish, find every gem, and never get hurt
    var _what = ["Finished", "All gems", "No bumps"];
    for (var _i = 0; _i < 3; _i++) {
        var _sx = 640 + (_i - 1) * 138;
        var _pop = clamp((end_t - 28 - _i * 22) / 12, 0, 1);
        tm_sprite(sStar, 0, _sx, 210, 1.7, 1.7, 0, make_colour_rgb(70, 60, 110), 0.3);
        if (earned[_i] && _pop > 0) tm_sprite(sStar, 0, _sx, 210, 1.9 + sin(_pop * 3.14) * 1.1, 1.9 + sin(_pop * 3.14) * 1.1, (1 - _pop) * 90, c_white, _pop);
        tm_text(_sx, 256, _what[_i], 0.42, earned[_i] ? _ink : make_colour_rgb(150, 145, 175), 1);
    }
    var _line = "Time " + tm_time(time);
    if (record) _line = "New best time! " + tm_time(time);
    else if (global.play_mode == "story") _line += "   Best " + tm_time(global.best_time[global.story_num]);
    tm_text(640, 298, _line, 0.5, _violet, 1);
    _y = 350;
}
if (state == "paused") {
    if (tm_button(460, _y, 360, 70, "Carry on", _teal)) state = "play";
    _y += 90;
}
if (_won && global.play_mode == "story" && global.story_num + 1 < array_length(global.story)) {
    if (tm_button(460, _y, 360, 70, "Next level", _teal)) {
        global.story_num += 1;
        global.level = global.story[global.story_num];
        tm_go(rmPlay);
    }
    _y += 90;
}
if (tm_button(460, _y, 360, 70, "Start again", _orange)) tm_go(rmPlay);
_y += 90;
if (tm_button(460, _y, 360, 70, global.play_mode == "test" ? "Back to building" : "Leave", _violet)) {
    tm_go(global.play_mode == "test" ? rmEditor : rmLevels);
}
