if (state == "won") {
    end_t += 1;
    // each star lands with a chime
    for (var _i = 0; _i < 3; _i++) {
        if (earned[_i] && end_t == 40 + _i * 22) tm_sound(sndStarUp);
    }
}
if (tm_key_back() || keyboard_check_pressed(ord("P"))) {
    if (state == "play") state = "paused";
    else if (state == "paused") state = "play";
}
