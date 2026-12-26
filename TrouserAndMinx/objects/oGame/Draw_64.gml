var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);

// hearts, stars, gems and magic along the top
draw_sprite_ext(sHeart, 0, 44, 44, 0.9, 0.9, 0, c_white, 1);
tm_text_bold(80, 18, "x " + string(hearts), 0.8, c_white, 0);
draw_sprite_ext(sStar, 0, 214, 44, 0.9, 0.9, 0, c_white, 1);
tm_text_bold(250, 18, "x " + string(stars), 0.8, c_white, 0);
if (gems_total > 0) {
    draw_sprite_ext(sGem, 0, 414, 44, 0.9, 0.9, 0, c_white, 1);
    tm_text_bold(450, 18, string(gems) + "/" + string(gems_total), 0.8, c_white, 0);
}
if (level.magic > 0) {
    draw_sprite_ext(sMagic, 0, 596, 22, 0.7, 0.7, 0, c_white, 1);
    tm_text_bold(656, 18, "x " + string(level.magic - instance_number(oMagic)), 0.8, c_white, 0);
}

if (state == "play") {
    tm_draw_pads();
    if (tm_button(1190, 20, 70, 56, "II", _violet)) state = "paused";
    tm_draw_message();
    exit;
}

// one box for paused, won and lost
tm_box(400, 150, 480, 420, make_colour_rgb(255, 250, 240), _ink);
var _title = "Paused";
if (state == "won") _title = "You did it!";
if (state == "lost") _title = "Out of hearts!";
tm_text(640, 180, _title, 1, _ink, 1);

var _y = 280;
if (state == "paused") {
    if (tm_button(460, _y, 360, 70, "Carry on", _teal)) state = "play";
    _y += 90;
}
if (state == "won" && global.play_mode == "story" && global.story_num + 1 < array_length(global.story)) {
    if (tm_button(460, _y, 360, 70, "Next level", _teal)) {
        global.story_num += 1;
        global.level = global.story[global.story_num];
        room_restart();
    }
    _y += 90;
}
if (tm_button(460, _y, 360, 70, "Start again", _orange)) room_restart();
_y += 90;
if (tm_button(460, _y, 360, 70, global.play_mode == "test" ? "Back to building" : "Leave", _violet)) {
    room_goto(global.play_mode == "test" ? rmEditor : rmLevels);
}
