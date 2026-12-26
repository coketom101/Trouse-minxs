// User Event 0: bumped! Hearts if we need one, stars if we do not.
if (used) exit;
used = true;
bump = 10;
pop = 40;
if (oGame.hearts < START_HEARTS) {
    prize = sHeart;
    oGame.hearts += 1;
    tm_sound(sndHeart);
} else {
    prize = sStar;
    oGame.stars += 3;
    tm_sound(sndPickup);
}
oGame.shake = max(oGame.shake, 3);
tm_puff(x + CELL / 2, y, c_yellow, 10);
