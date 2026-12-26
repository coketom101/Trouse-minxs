// ============================================================
//  TROUSER & MINX  -  THE NUMBERS THAT MAKE THE GAME FEEL RIGHT
//  New to making games? Start here! Change a number, press F5,
//  and see what happens. You can always change it back.
// ============================================================

#macro CELL            64     // size of one square in the level, in pixels
#macro ART             0.5    // pictures are drawn at double size so they stay sharp, then shrunk by this
#macro VIEW_W          1280   // how much of the level you can see across
#macro VIEW_H          720    // how much of the level you can see down

#macro START_HEARTS    3      // how many tries Trouser gets
#macro MAX_FALL        20     // the fastest Trouser can fall
#macro COYOTE_FRAMES   6      // you can still jump this long after leaving a ledge
#macro JUMP_BUFFER     7      // pressing jump a tiny bit early still counts
#macro DASH_SPEED      15     // how fast Trouser goes in a dash
#macro DASH_FRAMES     10     // how long a dash lasts
#macro DASH_REST       24     // how long before the next dash
#macro SLIDE_SPEED     3      // how fast Trouser slips down a wall
#macro WALL_KICK       8      // how hard a wall jump pushes away from the wall
#macro WALL_LOCK       9      // how long before you can steer after a wall jump
#macro FLOAT_SPEED     2.5    // slower than this at the top of a jump, you hang in the air a moment
#macro SPRING_POWER    27     // how hard the spring throws you up
#macro SHOT_SPEED      13     // how fast a thrown star flies
#macro MAGIC_FRAMES    330    // how long Minx's magic blocks last (60 = 1 second)
#macro MOVER_SPEED     2.5    // how fast a moving platform goes
#macro MOVER_RANGE     3      // how many squares it goes each way
#macro CRUMBLE_FRAMES  32     // how long a crumbling block holds you up
#macro CRUMBLE_BACK    180    // how long before it comes back
#macro CANNON_REST     130    // how long between cannon balls
#macro BALL_SPEED      4.5    // how fast a cannon ball flies
#macro DRAG_SPEED      12     // how fast Minx can move a blue block

#macro MY_SLOTS        8      // how many levels you can save
#macro LEVEL_ROWS      14     // how tall every level is, in squares
#macro MIN_COLS        20
#macro MAX_COLS        150

// Every square in a level is ONE letter. This is the whole list!
//   .  empty          G  ground          H  thin platform (jump up through it)
//   B  blue block (Minx can drag it)     S  spikes        T  spring
//   *  star           L  heart           M  gem
//   E  slime          K  prickle         Y  bee
//   W  platform that moves sideways      V  platform that moves up and down
//   R  crumbling block                   C  checkpoint
//   Q  surprise box (bump it from below) O  portal
//   N  key            D  locked door     Z  cannon
//   P  start          X  exit flag
//   b  bush           g  grass           r  rock
//   f  fence          a  arrow sign
#macro LEVEL_LETTERS   ".GHBST*LMEKYWVRQNDOZCPXbgrfa"

// The pieces you can place while playing, in the order they appear in the kit.
#macro KIT_LETTERS     "GHTWV"

/// Runs once when the game opens.
function tm_setup() {
    global.best_stars = [];
    global.best_time  = [];
    global.theme_names = ["Meadow", "Sunset", "Night", "Cave"];
    global.theme_tint  = [c_white, make_colour_rgb(255, 214, 200), make_colour_rgb(135, 150, 225), make_colour_rgb(170, 155, 215)];

    tm_input_setup();
    global.level      = undefined;
    global.play_mode  = "story"; // "story", "mine" or "test"
    global.story_num  = 0;
    global.edit_slot  = 0;
    global.fade       = 1;       // 1 is fully covered, 0 is clear
    global.fade_room  = undefined; // the room we are on our way to
    global.message    = "";
    global.message_t  = 0;

    ini_open("settings.ini");
    global.music_on   = ini_read_real("sound", "music", 1) == 1;
    global.sfx_on     = ini_read_real("sound", "effects", 1) == 1;
    global.unlocked   = ini_read_real("story", "unlocked", 0);
    tm_story_setup();
    // how many of the three stars each level has earned, and the quickest time
    for (var _i = 0; _i < array_length(global.story); _i++) {
        global.best_stars[_i] = ini_read_real("stars", global.story[_i].title, 0);
        global.best_time[_i]  = ini_read_real("time", global.story[_i].title, 0);
    }
    ini_close();
}

function tm_save_settings() {
    ini_open("settings.ini");
    ini_write_real("sound", "music", global.music_on ? 1 : 0);
    ini_write_real("sound", "effects", global.sfx_on ? 1 : 0);
    ini_write_real("story", "unlocked", global.unlocked);
    for (var _i = 0; _i < array_length(global.story); _i++) {
        ini_write_real("stars", global.story[_i].title, global.best_stars[_i]);
        ini_write_real("time", global.story[_i].title, global.best_time[_i]);
    }
    ini_close();
}

/// Play a sound effect, if effects are switched on.
function tm_sound(_snd) {
    if (global.sfx_on) audio_play_sound(_snd, 5, false);
}

/// Start or stop the tune to match the music setting.
function tm_music() {
    if (global.music_on) {
        if (!audio_is_playing(musTheme)) audio_play_sound(musTheme, 10, true);
    } else {
        audio_stop_sound(musTheme);
    }
}

/// Go to another room with a quick fade.
function tm_go(_room) {
    if (is_undefined(global.fade_room)) global.fade_room = _room;
}

/// Is the action moving? False while paused, after winning, and for the tiny stop when something is hit.
function tm_playing() {
    return oGame.state == "play" && oGame.freeze <= 0;
}

/// Show a little message at the top of the screen.
function tm_say(_text) {
    global.message = _text;
    global.message_t = 150;
}
