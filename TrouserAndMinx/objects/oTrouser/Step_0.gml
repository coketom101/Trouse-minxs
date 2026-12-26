for (var _i = array_length(trail) - 1; _i >= 0; _i--) {
    trail[_i].fade -= 0.08;
    if (trail[_i].fade <= 0) array_delete(trail, _i, 1);
}
if (!tm_playing()) {
    // remember a jump pressed during the tiny stop when something is hit
    if (oGame.freeze > 0 && tm_key_jump_pressed()) jump_wait = JUMP_BUFFER;
    exit;
}
var _rules = oGame.level;

// ---- 1. WHAT IS THE PLAYER PRESSING? ----
var _left  = tm_key_left();
var _right = tm_key_right();
var _side  = _right - _left;       // -1, 0 or 1
var _jump_now  = tm_key_jump_pressed();
var _jump_held = tm_key_jump();
var _throw = tm_key_throw_pressed();
var _dash_now = tm_key_dash_pressed();

// ---- 2. RUNNING ----
if (steer_lock > 0) {
    steer_lock -= 1;
} else {
    hsp += clamp(_side * _rules.run_speed - hsp, -0.9, 0.9);
    if (_side != 0) face = _side;
}

// ---- 3. JUMPING AND FALLING ----
var _floor = vsp >= 0 && tm_on_floor();
if (_floor) {
    coyote = COYOTE_FRAMES;
    can_dash = true;
} else {
    coyote -= 1;
}
if (_jump_now) jump_wait = JUMP_BUFFER; else jump_wait -= 1;

wall = 0;
if (!_floor) {
    if (place_meeting(x + 4, y, oSolid)) wall = 1;
    else if (place_meeting(x - 4, y, oSolid)) wall = -1;
}

// hang in the air for a moment at the top of a jump
var _pull = _rules.pull_down;
if (_jump_held && !_floor && abs(vsp) < FLOAT_SPEED) _pull *= 0.5;
vsp = min(vsp + _pull, MAX_FALL);

// push against a wall to slide down it slowly
sliding = wall != 0 && _side == wall && vsp > SLIDE_SPEED;
if (sliding) {
    vsp = SLIDE_SPEED;
    if (irandom_range(0, 5) == 0) tm_puff(x + wall * 16, y - 6, make_colour_rgb(255, 240, 215), 1);
}

if (jump_wait > 0 && coyote > 0) {
    vsp = -_rules.jump_power;
    hsp = clamp(hsp, -_rules.run_speed, _rules.run_speed);
    dash_t = 0;
    jump_wait = 0;
    coyote = 0;
    springing = false;
    squash = 1.25;
    tm_puff(x, y - 4, make_colour_rgb(255, 240, 215), 4);
    tm_sound(sndJump);
} else if (jump_wait > 0 && wall != 0) {
    // wall jump: up and away
    vsp = -_rules.jump_power * 0.9;
    hsp = -wall * WALL_KICK;
    face = -wall;
    steer_lock = WALL_LOCK;
    dash_t = 0;
    jump_wait = 0;
    springing = false;
    squash = 1.25;
    tm_puff(x + wall * 16, y - 20, make_colour_rgb(255, 240, 215), 8);
    tm_sound(sndJump);
}
// let go of jump early for a smaller hop
if (vsp < -6 && !_jump_held && !springing) vsp = -6;

// ---- DASH ----
if (dash_rest > 0) dash_rest -= 1;
if (_dash_now && can_dash && dash_rest <= 0) {
    if (_side != 0) face = _side;
    dash_t = DASH_FRAMES;
    dash_rest = DASH_REST;
    can_dash = false;
    steer_lock = 0;
    squash = 0.85;
    oGame.shake = max(oGame.shake, 3);
    tm_sound(sndDash);
}
if (dash_t > 0) {
    dash_t -= 1;
    vsp = 0;
    part_y = 0;
    springing = false;
    hsp = face * (dash_t > 0 ? DASH_SPEED : _rules.run_speed);
    if (dash_t mod 3 == 0) array_push(trail, { x : x, y : y, face : face, fade : 1 });
}

// ---- 4. MOVE, STOPPING AT WALLS ----
part_x += hsp;
var _mx = round(part_x);
part_x -= _mx;
if (!tm_move_x(_mx)) { hsp = 0; part_x = 0; dash_t = 0; }

part_y += vsp;
var _my = round(part_y);
part_y -= _my;
if (!tm_move_y(_my)) {
    if (_my < 0) {
        // bumped our head: is it a surprise box?
        var _box = instance_place(x, y - 2, oSurprise);
        if (_box != noone) { with (_box) event_user(0); }
    }
    vsp = 0;
    part_y = 0;
    springing = false;
}
x = clamp(x, 18, oGame.level_w - 18);

// ---- 5. THROW A STAR ----
if (_throw) {
    if (oGame.stars > 0) {
        oGame.stars -= 1;
        var _s = tm_make(x + face * 20, y - 32, -10, oShot);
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
    if (_hit.object_index == oKey)   { oGame.keys += 1;   tm_sound(sndHeart); tm_say("You found a key!"); }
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

_hit = instance_place(x + face * 4, y, oDoor);
if (_hit != noone) {
    if (oGame.keys > 0) {
        // the whole doorway opens, however tall it is
        oGame.keys -= 1;
        var _dx = _hit.x;
        var _dy = _hit.y;
        with (oDoor) {
            if (x == _dx && abs(y - _dy) <= CELL * 3) {
                tm_puff(x + CELL / 2, y + CELL / 2, c_yellow, 10);
                instance_destroy();
            }
        }
        tm_sound(sndFlag);
    } else if (global.message_t <= 0) {
        tm_say("Locked! Find a key.");
    }
}

if (port_rest > 0) port_rest -= 1;
_hit = instance_place(x, y, oPortal);
if (_hit != noone && port_rest <= 0 && instance_number(oPortal) > 1) {
    var _next = (_hit.num + 1) mod instance_number(oPortal);
    var _px = x;
    var _py = y;
    with (oPortal) {
        if (num == _next) { _px = x; _py = y + 40; }
    }
    tm_puff(x, y - 30, make_colour_rgb(120, 225, 255), 16);
    x = _px;
    y = _py;
    part_x = 0;
    part_y = 0;
    port_rest = 45;
    tm_puff(x, y - 30, make_colour_rgb(200, 170, 255), 16);
    tm_sound(sndMagic);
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
    tm_puff(x, y - 40, c_yellow, 40);
    with (oGame) event_user(1);
    exit;
}

// ---- 7. OUCH! ----
if (safe_time > 0) safe_time -= 1;
var _bumped = false;
_hit = instance_place(x, y, oEnemy);
if (_hit != noone) {
    var _spiky = _hit.object_index == oPrickle;
    if (dash_t > 0 && !_spiky) {
        // straight through!
        with (_hit) event_user(0);
        oGame.freeze = 4;
        oGame.shake = 7;
        can_dash = true;
        tm_sound(sndStomp);
    } else if (vsp > 1 && y < _hit.y - 14 && !_spiky) {
        // landing on top squashes slimes and bees, but prickles are far too spiky
        with (_hit) event_user(0);
        vsp = _jump_held ? -17 : -12;
        springing = true;
        can_dash = true;
        squash = 1.25;
        oGame.freeze = 4;
        oGame.shake = 5;
        tm_sound(sndStomp);
    } else if (safe_time <= 0) {
        _bumped = true;
    }
}
var _lost = y > oGame.level_h + 140 || place_meeting(x, y, oSpike);

if (_bumped || _lost) {
    oGame.hearts -= 1;
    oGame.hurts += 1;
    oGame.shake = 12;
    tm_sound(sndHurt);
    tm_puff(x, y - 30, c_red, 16);
    safe_time = 90;
    dash_t = 0;
    springing = false;
}
if (_lost) {
    // spikes and falling send us back to the last blue flag
    global.fade = 0.8;
    x = spawn_x;
    y = spawn_y;
    hsp = 0;
    vsp = 0;
    part_x = 0;
    part_y = 0;
    trail = [];
    // put the blue blocks back, in case we are stuck
    tm_build_reset();
    with (oBlock) { x = home_x; y = home_y; held = false; }
} else if (_bumped) {
    // enemies knock us back
    var _away = x < _hit.x ? -1 : 1;
    hsp = _away * 7;
    vsp = -9;
    face = -_away;
    steer_lock = 16;
    oGame.freeze = 6;
}
if ((_bumped || _lost) && oGame.hearts <= 0) oGame.state = "lost";

// ---- 8. PICK THE RIGHT PICTURE ----
var _down = tm_on_floor();
if (_down && !was_on_floor) {
    squash = 0.75;
    tm_puff(x, y - 4, make_colour_rgb(255, 240, 215), 5);
}
was_on_floor = _down;
squash += (1 - squash) * 0.2;
if (throw_t > 0) throw_t -= 1;
run_t += abs(hsp) * 0.06;
if (_down && abs(hsp) > 5 && irandom_range(0, 9) == 0) tm_puff(x - face * 14, y - 4, make_colour_rgb(255, 240, 215), 1);
