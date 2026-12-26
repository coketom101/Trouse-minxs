// a checkpoint is limp until Trouser reaches it, then it flies
if (on) wave += 0.12;
tm_sprite(on ? sFlagBlue : sFlagLimp, on ? floor(wave) mod 2 : 0, x, y, 1, 1, 0, image_blend, 1);
