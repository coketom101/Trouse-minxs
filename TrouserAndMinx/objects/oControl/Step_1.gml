// Begin Step: read the keyboard, mouse and fingers before anything else happens.
tm_input_read();
if (global.message_t > 0) global.message_t -= 1;
flap += 0.12;
// fade out, change room, fade back in
if (!is_undefined(global.fade_room)) {
    global.fade += 0.12;
    if (global.fade >= 1) {
        global.fade = 1;
        global.message_t = 0;
        room_goto(global.fade_room);
        global.fade_room = undefined;
    }
} else {
    global.fade = max(0, global.fade - 0.07);
}
if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());
