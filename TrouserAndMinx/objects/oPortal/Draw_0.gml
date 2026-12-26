spin += 3;
var _size = 1 + sin(spin * 0.03) * 0.04;
tm_sprite(sPortal, 0, x, y, _size, _size, spin, c_white, 1);
tm_sprite(sPortal, 1, x, y, _size, _size, -spin * 1.6, c_white, 1);
