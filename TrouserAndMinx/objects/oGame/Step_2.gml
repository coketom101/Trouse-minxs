// End Step: glide the camera after Trouser, looking a little way ahead.
if (instance_exists(oTrouser)) {
    var _tx = oTrouser.x + oTrouser.face * 90 - VIEW_W / 2;
    var _ty = oTrouser.y - VIEW_H * 0.6;
    cam_x += (_tx - cam_x) * 0.1;
    cam_y += (_ty - cam_y) * 0.12;
}
cam_x = clamp(cam_x, 0, max(0, level_w - VIEW_W));
cam_y = clamp(cam_y, 0, max(0, level_h - VIEW_H));
camera_set_view_pos(view_camera[0], round(cam_x), round(cam_y));
