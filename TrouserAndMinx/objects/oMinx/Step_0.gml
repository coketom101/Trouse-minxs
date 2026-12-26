x = global.hand_x;
y = global.hand_y;
if (oGame.state != "play") { drawing = false; exit; }

sparkle += 1;
if (sparkle mod 8 == 0 && (global.hand_down || !global.touch_on)) tm_puff(x, y, make_colour_rgb(200, 170, 255), 1);

if (global.hand_pressed) {
    var _block = instance_position(global.hand_x, global.hand_y, oBlock);
    if (_block != noone) {
        _block.held = true;
        tm_sound(sndClick);
    } else {
        // the pause button lives up here, so do not draw behind it
        drawing = global.gui_y > 90;
    }
}
if (!global.hand_down) drawing = false;

if (drawing && instance_number(oMagic) < oGame.level.magic) {
    var _x = floor(global.hand_x / CELL) * CELL;
    var _y = floor(global.hand_y / CELL) * CELL;
    var _x2 = _x + CELL - 1;
    var _y2 = _y + CELL - 1;
    if (collision_rectangle(_x, _y, _x2, _y2, oSolid, false, true) == noone
    &&  collision_rectangle(_x, _y, _x2, _y2, oThin, false, true) == noone
    &&  collision_rectangle(_x, _y, _x2, _y2, oTrouser, false, true) == noone) {
        instance_create_depth(_x, _y, 140, oMagic);
        tm_sound(sndMagic);
    }
}
