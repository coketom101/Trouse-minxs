if (tm_key_back() || keyboard_check_pressed(ord("P"))) {
    if (state == "play") state = "paused";
    else if (state == "paused") state = "play";
}
