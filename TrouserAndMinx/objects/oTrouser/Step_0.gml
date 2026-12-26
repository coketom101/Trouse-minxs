if (oGame.state != "play") exit;
var _rules = oGame.level;

// ---- 1. WHAT IS THE PLAYER PRESSING? ----
var _left  = tm_key_left();
var _right = tm_key_right();
var _jump_now  = tm_key_jump_pressed();
var _jump_held = tm_key_jump();
var _throw = tm_key_throw_pressed();

// ---- 2. RUNNING ----
var _want = (_right - _left) * _rules.run_speed;
hsp += clamp(_want - hsp, -0.9, 0.9);
if (_want != 0) face = sign(_want);

// ---- 3. JUMPING AND FALLING ----
var _floor = vsp >= 0 && tm_on_floor();
if (_floor) coyote = COYOTE_FRAMES; else coyote -= 1;
if (_jump_now) jump_wait = JUMP_BUFFER; else jump_wait -= 1;

vsp = min(vsp + _rules.pull_down, MAX_FALL);
if (jump_wait > 0 && coyote > 0) {
    vsp = -_rules.jump_power;
    jump_wait = 0;
    coyote = 0;
    springing = false;
    squash = 1.25;
    tm_sound(sndJump);
}
// let go of jump early for a smaller hop
if (vsp < -6 && !_jump_held && !springing) vsp = -6;

// ---- 4. MOVE, STOPPING AT WALLS ----
part_x += hsp;
var _mx = round(part_x);
part_x -= _mx;
if (!tm_move_x(_mx)) { hsp = 0; part_x = 0; }

part_y += vsp;
var _my = round(part_y);
part_y -= _my;
if (!tm_move_y(_my)) { vsp = 0; part_y = 0; springing = false; }
x = clamp(x, 18, oGame.level_w - 18);

// ---- 5. THROW A STAR ----
if (_throw) {
    if (oGame.stars > 0) {
        oGame.stars -= 1;
        var _s = instance_create_depth(x + face * 20, y - 32, -10, oShot);
        _s.hsp = face * SHOT_SPEED;
        throw_t = 12;
        tm_sound(sndThrow);
    } else {
        tm_say("No stars left! Look for more.");
    }
}

// ---- 6. THINGS WE TOUCH ----
var _hit = instance_place(x, y, oPickup);
if (_hit != noone) {
    if (_hit.object_index == oStar)  { oGame.stars += 3;  tm_sound(sndPickup); }
    if (_hit.object_index == oHeart) { oGame.hearts += 1; tm_sound(sndHeart); }
    if (_hit.object_index == oGem)   { oGame.gems += 1;   tm_sound(sndPickup); }
    tm_puff(_hit.x, _hit.y, c_yellow, 8);
    instance_destroy(_hit);
}

_hit = instance_place(x, y, oSpring);
if (_hit != noone && vsp >= 0) {
    vsp = -SPRING_POWER;
    springing = true;
    _hit.boing = 12;
    squash = 1.4;
    tm_sound(sndSpring);
}

_hit = instance_place(x, y, oCheckpoint);
if (_hit != noone && !_hit.on) {
    with (oCheckpoint) on = false;
    _hit.on = true;
    spawn_x = _hit.x;
    spawn_y = _hit.y;
    tm_puff(_hit.x, _hit.y - 60, c_aqua, 14);
    tm_sound(sndFlag);
}

if (place_meeting(x, y, oExit)) {
    oGame.state = "won";
    tm_sound(sndWin);
    tm_puff(x, y - 40, c_yellow, 40);
    if (global.play_mode == "story") {
        global.unlocked = max(global.unlocked, min(global.story_num + 1, array_length(global.story) - 1));
        tm_save_settings();
    } else {
        oGame.level.beaten = true;
        tm_slot_save(global.edit_slot, oGame.level);
    }
    exit;
}

// ---- 7. OUCH! ----
if (safe_time > 0) safe_time -= 1;
var _hurt = y > oGame.level_h + 140;
if (place_meeting(x, y, oSpike)) _hurt = true;
_hit = instance_place(x, y, oEnemy);
if (_hit != noone && safe_time <= 0) {
    // landing on top of a slime squashes it, but prickles are far too spiky
    if (vsp > 1 && y < _hit.y - 14 && _hit.object_index == oSlime) {
        with (_hit) event_user(0);
        vsp = -12;
        springing = true;
        tm_sound(sndStomp);
    } else {
        _hurt = true;
    }
}
if (_hurt) {
    oGame.hearts -= 1;
    tm_sound(sndHurt);
    tm_puff(x, y - 30, c_red, 16);
    x = spawn_x;
    y = spawn_y;
    hsp = 0;
    vsp = 0;
    part_x = 0;
    part_y = 0;
    safe_time = 90;
    // put the blue blocks back, in case we are stuck
    with (oBlock) { x = home_x; y = home_y; held = false; }
    if (oGame.hearts <= 0) oGame.state = "lost";
}

// ---- 8. PICK THE RIGHT PICTURE ----
var _down = tm_on_floor();
if (_down && !was_on_floor) squash = 0.75;
was_on_floor = _down;
squash += (1 - squash) * 0.2;
if (throw_t > 0) throw_t -= 1;
run_t += abs(hsp) * 0.045;
