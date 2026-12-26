// Runs the play room: builds the level, follows Trouser and shows the hearts.
depth = 1000;   // far away, so the sky is drawn behind everything
level = global.level;
hearts = START_HEARTS;
stars = level.stars;
gems = 0;
state = "play";   // "play", "paused", "won" or "lost"
cam_x = 0;
cam_y = 0;
level_w = level.cols * CELL;
level_h = level.rows * CELL;

for (var _r = 0; _r < level.rows; _r++) {
    for (var _c = 0; _c < level.cols; _c++) tm_spawn(level, _c, _r);
}
gems_total = instance_number(oGem);
instance_create_depth(0, 0, -100, oMinx);

if (instance_exists(oTrouser)) {
    cam_x = clamp(oTrouser.x - VIEW_W / 2, 0, max(0, level_w - VIEW_W));
    cam_y = clamp(oTrouser.y - VIEW_H * 0.6, 0, max(0, level_h - VIEW_H));
}
camera_set_view_pos(view_camera[0], round(cam_x), round(cam_y));
