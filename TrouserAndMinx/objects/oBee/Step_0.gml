if (!tm_playing()) exit;
anim += 0.35;
if (abs(x + walk * face - home_x) > CELL * 2.5 || place_meeting(x + face * 4, y, oSolid)) face = -face;
else x += walk * face;
y = home_y + sin(anim * 0.18) * 10;
