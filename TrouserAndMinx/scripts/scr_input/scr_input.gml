// Keyboard, mouse and touch all end up here, so the rest of the game does not care
// whether you are on a computer or a phone.
//
//   global.pad       which thumb buttons are held down on a touch screen
//   global.hand_x/y  where Minx is, in the level
//   global.gui_x/y   where Minx is, on the screen

function tm_input_setup() {
    global.touch_on = (os_type == os_android || os_type == os_ios);
    global.pad      = { left : false, right : false, jump : false, toss : false, dash : false };
    global.pad_old  = { left : false, right : false, jump : false, toss : false, dash : false };
    global.finger   = ["", "", "", "", ""];   // what each finger is doing: "", "pad" or "hand"
    global.hand_x = 0;
    global.hand_y = 0;
    global.gui_x = 0;
    global.gui_y = 0;
    global.hand_down = false;
    global.hand_pressed = false;
    global.click = false;
}

/// Which thumb button is at this spot on the screen? They only exist while playing.
function tm_pad_at(_x, _y) {
    if (!global.touch_on || !instance_exists(oGame)) return "";
    if (oGame.state != "play" || _y < 405) return "";
    if (_x < 165) return "left";
    if (_x < 340) return "right";
    if (_x > 1105) return "jump";
    if (_x > 945 && _y > 552) return "toss";
    if (_x > 945) return "dash";
    return "";
}

/// Read every finger. Runs at the start of each frame.
function tm_input_read() {
    global.pad_old = global.pad;
    var _pad = { left : false, right : false, jump : false, toss : false, dash : false };
    var _hand = -1;
    for (var _d = 0; _d < 5; _d++) {
        if (!device_mouse_check_button(_d, mb_left)) {
            global.finger[_d] = "";
            continue;
        }
        var _x = device_mouse_x_to_gui(_d);
        var _y = device_mouse_y_to_gui(_d);
        var _spot = tm_pad_at(_x, _y);
        // a finger keeps the job it had when it first touched the screen
        if (global.finger[_d] == "") global.finger[_d] = (_spot != "") ? "pad" : "hand";
        if (global.finger[_d] == "pad") {
            if (_spot == "left")  _pad.left = true;
            if (_spot == "right") _pad.right = true;
            if (_spot == "jump")  _pad.jump = true;
            if (_spot == "toss")  _pad.toss = true;
            if (_spot == "dash")  _pad.dash = true;
        } else if (_hand == -1) {
            _hand = _d;
        }
    }
    global.pad = _pad;

    var _down = _hand != -1;
    if (_down || !global.touch_on) {
        var _use = max(_hand, 0);
        global.hand_x = device_mouse_x(_use);
        global.hand_y = device_mouse_y(_use);
        global.gui_x = device_mouse_x_to_gui(_use);
        global.gui_y = device_mouse_y_to_gui(_use);
    }
    global.hand_pressed = _down && !global.hand_down;
    global.hand_down = _down;
    global.click = global.hand_pressed && is_undefined(global.fade_room);   // no clicking while the screen fades
}

function tm_key_left()  { return keyboard_check(vk_left)  || keyboard_check(ord("A")) || global.pad.left; }
function tm_key_right() { return keyboard_check(vk_right) || keyboard_check(ord("D")) || global.pad.right; }
function tm_key_jump()  { return keyboard_check(vk_space) || keyboard_check(vk_up) || keyboard_check(ord("W")) || global.pad.jump; }

function tm_key_jump_pressed() {
    return keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))
        || (global.pad.jump && !global.pad_old.jump);
}
function tm_key_throw_pressed() {
    return keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("F")) || (global.pad.toss && !global.pad_old.toss);
}

function tm_key_dash_pressed() {
    return keyboard_check_pressed(vk_shift) || keyboard_check_pressed(ord("C")) || (global.pad.dash && !global.pad_old.dash);
}

function tm_key_build_pressed() { return keyboard_check_pressed(ord("B")); }

/// Escape on a keyboard, or the Back button on an Android phone.
function tm_key_back() {
    return keyboard_check_pressed(vk_escape) || (os_type == os_android && keyboard_check_pressed(vk_backspace));
}

/// Draw the thumb buttons, brighter while they are held.
function tm_draw_pads() {
    if (!global.touch_on) return;
    tm_sprite(sPad, 0, 92, 610, 1, 1, 0, c_white, global.pad.left ? 0.95 : 0.55);
    tm_sprite(sPad, 1, 256, 610, 1, 1, 0, c_white, global.pad.right ? 0.95 : 0.55);
    tm_sprite(sPad, 2, 1186, 560, 1, 1, 0, c_white, global.pad.jump ? 0.95 : 0.55);
    tm_sprite(sPad, 4, 1026, 480, 1, 1, 0, c_white, global.pad.dash ? 0.95 : 0.55);
    tm_sprite(sPad, 3, 1022, 632, 1, 1, 0, c_white, global.pad.toss ? 0.95 : 0.55);
}
