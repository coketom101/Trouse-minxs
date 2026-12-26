if (state == "won") {
    end_t += 1;
    // each star lands with a chime
    for (var _i = 0; _i < 3; _i++) {
        if (earned[_i] && end_t == 40 + _i * 22) tm_sound(sndStarUp);
    }
}
if (state == "build") {
    if (keyboard_check(vk_right) || keyboard_check(ord("D"))) look += 14;
    if (keyboard_check(vk_left)  || keyboard_check(ord("A"))) look -= 14;
    if (global.hand_down && global.gui_y > 280 && global.gui_y < 390) {
        if (global.gui_x < 70) look -= 14;
        if (global.gui_x > VIEW_W - 70) look += 14;
    }
    if (keyboard_check(vk_up)   || keyboard_check(ord("W"))) look_y -= 14;
    if (keyboard_check(vk_down) || keyboard_check(ord("S"))) look_y += 14;
    if (global.hand_down && global.gui_x > VIEW_W - 70) {
        if (global.gui_y > 180 && global.gui_y <= 280) look_y -= 14;
        if (global.gui_y >= 390 && global.gui_y < 490) look_y += 14;
    }
    look_y = clamp(look_y, -600, 600);
    look = clamp(look, -900, 900);
    if (tm_key_build_pressed() || tm_key_back()) tm_build_close();
    exit;
}
if (state == "play" && tm_key_build_pressed() && tm_kit_count(level.kit) > 0) {
    tm_build_open();
    exit;
}
if (tm_key_back() || keyboard_check_pressed(ord("P"))) {
    if (state == "play") state = "paused";
    else if (state == "paused") state = "play";
}
