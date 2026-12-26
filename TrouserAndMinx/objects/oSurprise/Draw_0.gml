if (pop > 0) tm_sprite(prize, 0, x + CELL / 2, y - 24 - (40 - pop) * 0.9, 1, 1, 0, c_white, min(1, pop / 12));
tm_sprite(sSurprise, used ? 1 : 0, x, y - sin(bump / 10 * 3.14) * 12, 1, 1, 0, image_blend, 1);
