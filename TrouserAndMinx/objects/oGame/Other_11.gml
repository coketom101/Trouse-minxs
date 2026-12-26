// User Event 1: Trouser reached the flag. Work out the stars and save them.
state = "won";
tm_sound(sndWin);
earned = [true, gems >= gems_total, hurts == 0];
for (var _i = 0; _i < 3; _i++) {
    if (earned[_i]) stars_won += 1;
}
if (global.play_mode == "story") {
    var _n = global.story_num;
    global.unlocked = max(global.unlocked, min(_n + 1, array_length(global.story) - 1));
    global.best_stars[_n] = max(global.best_stars[_n], stars_won);
    if (global.best_time[_n] == 0 || time < global.best_time[_n]) {
        record = global.best_time[_n] > 0;
        global.best_time[_n] = time;
    }
    tm_save_settings();
} else {
    level.beaten = true;
    tm_slot_save(global.edit_slot, level);
}
