// Draw GUI End: Minx goes on top of everything.
if (global.fade > 0) {
    draw_set_alpha(global.fade);
    draw_set_colour(make_colour_rgb(28, 18, 56));
    draw_rectangle(0, 0, VIEW_W, VIEW_H, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
if (global.touch_on && !global.hand_down) exit;   // no finger down, no pointer
var _frame = global.hand_down ? 2 : floor(flap) mod 2;
tm_sprite(sMinx, _frame, global.gui_x, global.gui_y, 1, 1, 0, c_white, 1);
