// The boss object. It is made once, in the first room, and never goes away.
tm_setup();
display_set_gui_size(VIEW_W, VIEW_H);
gpu_set_texfilter(true);          // smooth pictures when the window is stretched
window_set_cursor(cr_none);       // Minx is our mouse pointer instead
randomise();
flap = 0;
tm_music();
room_goto(rmTitle);
