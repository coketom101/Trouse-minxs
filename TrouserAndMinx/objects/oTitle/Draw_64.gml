tm_backdrop(0, scroll);
draw_sprite(sTrouserRun, floor(run_t) mod 6, 250, 640);
draw_sprite(sSlime, floor(run_t / 2) mod 2, 1040, 640);

var _panel = make_colour_rgb(255, 250, 240);
var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);

if (page == "menu") {
    tm_text_bold(640, 60, "TROUSER", 2, _orange, 1);
    tm_text_bold(640, 158, "& MINX", 1.5, _violet, 1);
    if (tm_button(460, 280, 360, 80, "Play", _teal)) { global.play_mode = "story"; room_goto(rmLevels); }
    if (tm_button(460, 380, 360, 80, "Build a level", _orange)) { global.play_mode = "mine"; room_goto(rmLevels); }
    if (tm_button(460, 480, 360, 80, "Options", _violet)) page = "options";
    if (tm_button(460, 580, 360, 80, "Exit", make_colour_rgb(120, 125, 150))) game_end();
} else {
    tm_box(390, 110, 500, 500, _panel, _ink);
    tm_text(640, 140, "Options", 1, _ink, 1);
    if (tm_button(440, 240, 400, 80, global.music_on ? "Music: on" : "Music: off", global.music_on ? _teal : c_gray)) {
        global.music_on = !global.music_on;
        tm_music();
        tm_save_settings();
    }
    if (tm_button(440, 350, 400, 80, global.sfx_on ? "Sounds: on" : "Sounds: off", global.sfx_on ? _teal : c_gray)) {
        global.sfx_on = !global.sfx_on;
        tm_save_settings();
    }
    if (tm_button(440, 490, 400, 80, "Back", _violet)) page = "menu";
}
