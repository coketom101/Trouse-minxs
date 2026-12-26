x += hsp;
y += vsp;
vsp += 0.2;
life -= 1;
image_xscale = life / 24;
image_yscale = image_xscale;
if (life <= 0) instance_destroy();
