// The level builder. Pick something from the toolbox and draw it with the mouse.
depth = 100;
level = global.level;
global.play_mode = "mine";

tools = ["G", "H", "B", "S", "T", "*", "L", "M", "E", "K", "Y", "W", "V", "R", "C", "P", "X", "b", "g", "r", "f", "a", "."];
tool_names = ["Ground", "Thin platform: jump up through it", "Blue block: Minx can drag it", "Spikes: ouch!",
    "Spring: boing!", "Star: gives 3 stars to throw", "Heart: one extra try", "Gem: collect them all",
    "Slime: jump on it or throw a star", "Prickle: only stars can stop it", "Bee: bounce on it or dash through",
    "Moving platform: side to side", "Moving platform: up and down", "Cracked block: falls when you stand on it", "Checkpoint: come back here if you get hurt",
    "Start: where Trouser begins", "Exit: reach this to win", "Bush", "Grass", "Rock", "Fence", "Arrow sign",
    "Rubber: rub things out (or use the right mouse button)"];
tool = 0;

top = 72;                               // the grid sits under the top bar
size = 37;                              // how big one square looks in the builder
grid_h = size * LEVEL_ROWS;
scroll = 0;                             // how far along the level we are looking, in squares
seen = VIEW_W / size;                   // how many squares fit across the screen

panel = "";                             // "", "rules", "share", "name" or "leave"
painting = false;
last_c = 0;
last_r = 0;
undo_list = [];
changed = false;

/// Remember the level as it is now, so Undo can bring it back.
remember = function() {
    array_push(undo_list, tm_level_to_text(level));
    if (array_length(undo_list) > 60) array_delete(undo_list, 0, 1);
};

/// Go back one step.
undo = function() {
    if (array_length(undo_list) == 0) { tm_say("Nothing to undo"); return; }
    level = tm_level_from_text(array_pop(undo_list));
    global.level = level;
    changed = true;
};

save = function() {
    tm_slot_save(global.edit_slot, level);
    changed = false;
};

/// Finished typing the name.
name_done = function() {
    level.title = tm_clean_name(level.title);
    changed = true;
    panel = "";
    keyboard_virtual_hide();
};

/// Put one letter into the grid.
place = function(_c, _r, _ch) {
    if (_c < 0 || _r < 0 || _c >= level.cols || _r >= level.rows) return;
    var _old = level.grid[_r][_c];
    if (_old == _ch) return;
    // every level must keep one start and one exit
    if (_old == "P" || _old == "X") return;
    if (_ch == "P" || _ch == "X") {
        for (var _y = 0; _y < level.rows; _y++) {
            for (var _x = 0; _x < level.cols; _x++) {
                if (level.grid[_y][_x] == _ch) level.grid[_y][_x] = ".";
            }
        }
    }
    level.grid[_r][_c] = _ch;
    level.beaten = false;
    changed = true;
};

/// Make the level longer or shorter.
resize = function(_cols) {
    _cols = clamp(_cols, MIN_COLS, MAX_COLS);
    for (var _r = 0; _r < level.rows; _r++) {
        for (var _c = _cols; _c < level.cols; _c++) {
            if (level.grid[_r][_c] == "P" || level.grid[_r][_c] == "X") {
                tm_say("Move the start and exit back a bit first");
                return;
            }
        }
    }
    for (var _r = 0; _r < level.rows; _r++) {
        var _line = array_create(_cols, ".");
        for (var _c = 0; _c < _cols; _c++) {
            if (_c < level.cols) _line[_c] = level.grid[_r][_c];
            else if (_r >= level.rows - 2) _line[_c] = "G";
        }
        level.grid[_r] = _line;
    }
    level.cols = _cols;
    level.beaten = false;
};
