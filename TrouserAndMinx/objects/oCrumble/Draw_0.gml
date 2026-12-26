if (gone > 0) exit;
var _wob = shaking > 0 ? random_range(-2.5, 2.5) : 0;
var _mid = CELL / 2 * (1 - grow);
tm_sprite(sCrumble, shaking > 0 ? 1 : 0, x + _mid + _wob, y + _mid, grow, grow, 0, image_blend, 1);
