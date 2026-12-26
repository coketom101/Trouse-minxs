tm_backdrop(0, scroll);

// the land slides by underneath
var _first = floor(scroll * 2 / CELL);
var _slip = (scroll * 2) mod CELL;
for (var _c = -1; _c <= 21; _c++) {
    var _col = (_first + _c + strip.cols) mod strip.cols;
    for (var _r = 0; _r < 2; _r++) tm_draw_cell(strip, _col, _r, round(_c * CELL - _slip), 592 + _r * CELL, c_white);
}
tm_sprite(sShadow, 0, 250, 656, 1.6, 1.4, 0, c_white, 0.8);
tm_sprite(sTrouserRun, floor(run_t) mod 8, 250, 656, 1.6, 1.6, 0, c_white, 1);
tm_sprite(sMinx, floor(run_t / 2) mod 2, 990, 400 + sin(run_t * 0.3) * 16, 1.7, 1.7, 0, c_white, 1);
tm_sprite(sSlime, floor(run_t / 2) mod 2, 1090, 656, 1.4, 1.4, 0, c_white, 1);
tm_vignette();

var _panel = make_colour_rgb(255, 250, 240);
var _ink = make_colour_rgb(43, 33, 64);
var _teal = make_colour_rgb(20, 170, 165);
var _orange = make_colour_rgb(255, 122, 66);
var _violet = make_colour_rgb(126, 87, 232);

if (page == "menu") {
    tm_sprite(sLogo, 0, 640, 140 + sin(run_t * 0.15) * 4, 1, 1, 0, c_white, 1);
    if (tm_button(470, 276, 340, 74, "Play", _teal)) { global.play_mode = "story"; tm_go(rmLevels); }
    if (tm_button(470, 366, 340, 74, "Build a level", _orange)) { global.play_mode = "mine"; tm_go(rmLevels); }
    if (tm_button(470, 456, 340, 74, "Options", _violet)) page = "options";
    if (tm_button(470, 546, 340, 74, "Exit", make_colour_rgb(120, 125, 150))) game_end();
} else {
    tm_box(390, 110, 500, 500, _panel);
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
