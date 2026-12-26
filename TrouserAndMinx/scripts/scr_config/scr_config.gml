// ============================================================
//  TROUSER & MINX  -  THE NUMBERS THAT MAKE THE GAME FEEL RIGHT
//  New to making games? Start here! Change a number, press F5,
//  and see what happens. You can always change it back.
// ============================================================

#macro CELL            64     // size of one square in the level, in pixels
#macro VIEW_W          1280   // how much of the level you can see across
#macro VIEW_H          720    // how much of the level you can see down

#macro START_HEARTS    3      // how many tries Trouser gets
#macro MAX_FALL        20     // the fastest Trouser can fall
#macro COYOTE_FRAMES   6      // you can still jump this long after leaving a ledge
#macro JUMP_BUFFER     7      // pressing jump a tiny bit early still counts
#macro SPRING_POWER    27     // how hard the spring throws you up
#macro SHOT_SPEED      13     // how fast a thrown star flies
#macro MAGIC_FRAMES    330    // how long Minx's magic blocks last (60 = 1 second)
#macro DRAG_SPEED      12     // how fast Minx can move a blue block

#macro MY_SLOTS        8      // how many levels you can save
#macro LEVEL_ROWS      14     // how tall every level is, in squares
#macro MIN_COLS        20
#macro MAX_COLS        150

// Every square in a level is ONE letter. This is the whole list!
//   .  empty          G  ground          H  thin platform (jump up through it)
//   B  blue block (Minx can drag it)     S  spikes        T  spring
//   *  star           L  heart           M  gem
//   E  slime          K  prickle         C  checkpoint
//   P  start          X  exit flag
//   b  bush           g  grass           r  rock
//   f  fence          a  arrow sign
#macro LEVEL_LETTERS   ".GHBST*LMEKCPXbgrfa"

/// Runs once when the game opens.
function tm_setup() {
    global.theme_names = ["Meadow", "Sunset", "Night", "Cave"];
    global.theme_tint  = [c_white, make_colour_rgb(255, 222, 200), make_colour_rgb(160, 175, 230), make_colour_rgb(190, 180, 205)];

    tm_input_setup();
    global.level      = undefined;
    global.play_mode  = "story"; // "story", "mine" or "test"
    global.story_num  = 0;
    global.edit_slot  = 0;
    global.message    = "";
    global.message_t  = 0;

    ini_open("settings.ini");
    global.music_on   = ini_read_real("sound", "music", 1) == 1;
    global.sfx_on     = ini_read_real("sound", "effects", 1) == 1;
    global.unlocked   = ini_read_real("story", "unlocked", 0);
    ini_close();

    tm_story_setup();
}

function tm_save_settings() {
    ini_open("settings.ini");
    ini_write_real("sound", "music", global.music_on ? 1 : 0);
    ini_write_real("sound", "effects", global.sfx_on ? 1 : 0);
    ini_write_real("story", "unlocked", global.unlocked);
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

/// Show a little message at the top of the screen.
function tm_say(_text) {
    global.message = _text;
    global.message_t = 150;
}
