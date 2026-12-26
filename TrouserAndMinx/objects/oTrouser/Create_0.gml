// Our hero! Arrow keys or A and D to run, Space, Up or W to jump, X or F to throw a star.
// On a phone, use the thumb buttons. (All of this is in scr_input.)
hsp = 0;            // speed sideways
vsp = 0;            // speed up and down
part_x = 0;         // left-over bits of a pixel
part_y = 0;
face = 1;           // 1 is right, -1 is left
coyote = 0;
jump_wait = 0;
springing = false;
spawn_x = x;
spawn_y = y;
safe_time = 0;      // flashing time after being hurt
run_t = 0;
throw_t = 0;
squash = 1;
was_on_floor = true;
