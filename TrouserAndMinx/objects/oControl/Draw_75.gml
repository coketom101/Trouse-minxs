// Draw GUI End: Minx goes on top of everything.
if (global.touch_on && !global.hand_down) exit;   // no finger down, no pointer
var _frame = global.hand_down ? 2 : floor(flap) mod 2;
draw_sprite(sMinx, _frame, global.gui_x, global.gui_y);
