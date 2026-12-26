// Begin Step: read the keyboard, mouse and fingers before anything else happens.
tm_input_read();
if (global.message_t > 0) global.message_t -= 1;
flap += 0.12;
if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());
