// Runs the play room: builds the level, follows Trouser and shows the hearts.
depth = 1000;   // far away, so the sky is drawn behind everything
level = global.level;
hearts = START_HEARTS;
stars = level.stars;
gems = 0;
state = "play";   // "play", "build", "paused", "won" or "lost"
time = 0;         // frames since the start
freeze = 0;       // a tiny stop when something is hit, to make it feel solid
shake = 0;        // how much the camera is shaking
hurts = 0;        // how many times Trouser has been hurt
end_t = 0;        // counts up after winning, to bring the stars in one at a time
earned = [false, false, false];
stars_won = 0;
record = false;
keys = 0;
// building while playing: see scr_build
kit_left = [];
array_copy(kit_left, 0, level.kit, 0, array_length(level.kit));
kit_tool = 0;
fresh = [];       // pieces placed since Build was pressed
placed = [];      // every piece placed since the last fall
look_y = 0;       // and up and down
look = 0;         // looking along the level while building
cam_x = 0;
cam_y = 0;
view_x = 0;       // where the camera ends up, with any shaking added
view_y = 0;
level_w = level.cols * CELL;
level_h = level.rows * CELL;

for (var _r = 0; _r < level.rows; _r++) {
    for (var _c = 0; _c < level.cols; _c++) tm_spawn(level, _c, _r, level.grid[_r][_c]);
}
gems_total = instance_number(oGem);
tm_make(0, 0, -100, oMinx);

if (instance_exists(oTrouser)) {
    cam_x = clamp(oTrouser.x - VIEW_W / 2, 0, max(0, level_w - VIEW_W));
    cam_y = clamp(oTrouser.y - VIEW_H * 0.6, 0, max(0, level_h - VIEW_H));
}
if (level.tip != "") { tm_say(tm_tip(level.tip)); global.message_t = 330; }
view_x = round(cam_x);
view_y = round(cam_y);
camera_set_view_pos(view_camera[0], view_x, view_y);
