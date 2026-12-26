// End Step: glide the camera after Trouser, looking a little way ahead.
if (instance_exists(oTrouser)) {
    var _tx = oTrouser.x + oTrouser.face * 90 + look - VIEW_W / 2;
    var _ty = oTrouser.y - VIEW_H * 0.6 + (state == "build" ? 124 : 0) + look_y;
    cam_x += (_tx - cam_x) * 0.1;
    cam_y += (_ty - cam_y) * 0.12;
}
cam_x = clamp(cam_x, 0, max(0, level_w - VIEW_W));
var _panel = state == "build" ? 124 : 0;   // lift the level clear of the kit while building
cam_y = clamp(cam_y, 0, max(0, level_h - VIEW_H) + _panel);
var _sx = 0;
var _sy = 0;
if (shake > 0.5 && state == "play") {
    _sx = random_range(-shake, shake);
    _sy = random_range(-shake, shake);
    shake *= 0.86;
}
view_x = round(cam_x + _sx);
view_y = round(cam_y + _sy);
camera_set_view_pos(view_camera[0], view_x, view_y);
