// A level is a struct: a name, some rules, and a grid of letters.
// grid[row][col] is one letter. See scr_config for what each letter means.

function tm_level_blank(_name) {
    var _lv = {
        title : _name, theme : 0, magic : 0, stars : 10,
        run_speed : 6, jump_power : 18, pull_down : 0.8,
        beaten : false, tip : "", kit : [3, 2, 1, 1, 1], cols : 60, rows : LEVEL_ROWS, grid : []
    };
    for (var _r = 0; _r < LEVEL_ROWS; _r++) {
        var _line = array_create(60, ".");
        if (_r >= LEVEL_ROWS - 2) {
            for (var _c = 0; _c < 60; _c++) _line[_c] = "G";
        }
        _lv.grid[_r] = _line;
    }
    _lv.grid[LEVEL_ROWS - 3][2] = "P";
    _lv.grid[LEVEL_ROWS - 3][20] = "X";
    return _lv;
}

/// Build a level from rows of text, like the ones in scr_story_levels.
function tm_level_from_rows(_name, _theme, _magic, _rows, _tip = "", _kit = "") {
    var _lv = tm_level_blank(_name);
    _lv.theme = _theme;
    _lv.magic = _magic;
    _lv.tip = _tip;
    _lv.kit = tm_kit_from_text(_kit);
    _lv.cols = string_length(_rows[0]);
    _lv.rows = array_length(_rows);
    _lv.grid = [];
    for (var _r = 0; _r < _lv.rows; _r++) {
        var _line = array_create(_lv.cols, ".");
        for (var _c = 0; _c < _lv.cols; _c++) _line[_c] = string_char_at(_rows[_r], _c + 1);
        _lv.grid[_r] = _line;
    }
    return _lv;
}

/// What letter is at this square? Outside the level counts as empty.
function tm_cell(_lv, _c, _r) {
    if (_c < 0 || _r < 0 || _c >= _lv.cols || _r >= _lv.rows) return ".";
    return _lv.grid[_r][_c];
}

/// Same, but the ground carries on past the sides and the bottom so edges look tidy.
function tm_is_ground(_lv, _c, _r) {
    if (_r < 0) return false;
    _c = clamp(_c, 0, _lv.cols - 1);
    _r = min(_r, _lv.rows - 1);
    return _lv.grid[_r][_c] == "G";
}

/// Which ground picture fits here? Adds 1, 2, 4, 8 for an open top, right, bottom, left.
function tm_ground_frame(_lv, _c, _r) {
    var _f = 0;
    if (!tm_is_ground(_lv, _c, _r - 1)) _f += 1;
    if (!tm_is_ground(_lv, _c + 1, _r)) _f += 2;
    if (!tm_is_ground(_lv, _c, _r + 1)) _f += 4;
    if (!tm_is_ground(_lv, _c - 1, _r)) _f += 8;
    // there are two sets of ground pictures; mix them so the land does not look copied and pasted
    if ((_c * 7 + _r * 5) mod 3 == 0) _f += 16;
    return _f;
}

/// Thin platforms round off their ends: adds 1 for an open right, 2 for an open left.
function tm_thin_frame(_lv, _c, _r) {
    var _f = 0;
    var _right = tm_cell(_lv, _c + 1, _r);
    var _left = tm_cell(_lv, _c - 1, _r);
    if (_right != "H" && _right != "G") _f += 1;
    if (_left != "H" && _left != "G") _f += 2;
    return _f;
}

/// Spikes stick to whatever they are next to: floor, then ceiling, then walls.
function tm_spike_sprite(_lv, _c, _r) {
    if (tm_is_ground(_lv, _c, _r + 1)) return sSpikeUp;
    if (tm_is_ground(_lv, _c, _r - 1) || tm_cell(_lv, _c, _r - 1) == "H") return sSpikeDown;
    if (tm_cell(_lv, _c - 1, _r) == "G") return sSpikeRight;
    if (tm_cell(_lv, _c + 1, _r) == "G") return sSpikeLeft;
    return sSpikeUp;
}

/// The picture for a letter (used by the builder's toolbox and grid).
function tm_letter_sprite(_ch) {
    switch (_ch) {
        case "G": return sGround;
        case "H": return sThin;
        case "B": return sBlock;
        case "S": return sSpikeUp;
        case "T": return sSpring;
        case "*": return sStar;
        case "L": return sHeart;
        case "M": return sGem;
        case "E": return sSlime;
        case "K": return sPrickle;
        case "Y": return sBee;
        case "W": return sMover;
        case "V": return sMover;
        case "R": return sCrumble;
        case "Q": return sSurprise;
        case "N": return sKey;
        case "D": return sDoor;
        case "O": return sPortal;
        case "Z": return sCannon;
        case "C": return sFlagBlue;
        case "P": return sTrouserIdle;
        case "X": return sFlagExit;
        case "b": return sBush;
        case "g": return sGrass;
        case "r": return sRock;
        case "f": return sFence;
        case "a": return sArrow;
    }
    return -1;
}

/// What to call each piece in the builder.
function tm_letter_name(_ch) {
    switch (_ch) {
        case "G": return "Ground";
        case "H": return "Thin platform: jump up through it";
        case "B": return "Blue block: Minx can drag it";
        case "R": return "Cracked block: falls when stood on";
        case "S": return "Spikes: ouch!";
        case "T": return "Spring: boing!";
        case "W": return "Moving platform: side to side";
        case "V": return "Moving platform: up and down";
        case "O": return "Portal: go in one, come out of the next";
        case "Z": return "Cannon: fires at Trouser";
        case "*": return "Star: gives 3 stars to throw";
        case "L": return "Heart: one extra try";
        case "M": return "Gem: collect them all";
        case "Q": return "Surprise box: bump it from below";
        case "N": return "Key: opens one door";
        case "D": return "Door: needs a key";
        case "E": return "Slime: jump on it or throw a star";
        case "K": return "Prickle: only stars can stop it";
        case "Y": return "Bee: bounce on it or dash through";
        case "C": return "Checkpoint: come back here if hurt";
        case "P": return "Start: where Trouser begins";
        case "X": return "Exit: reach this to win";
        case "b": return "Bush";
        case "g": return "Grass";
        case "r": return "Rock";
        case "f": return "Fence";
        case "a": return "Arrow sign";
    }
    return "Rubber: rub things out";
}

/// Draw one square of a level at a spot on the screen.
function tm_draw_cell(_lv, _c, _r, _x, _y, _tint) {
    var _ch = _lv.grid[_r][_c];
    if (_ch == ".") return;
    var _spr = tm_letter_sprite(_ch);
    var _frame = 0;
    if (_ch == "G") _frame = tm_ground_frame(_lv, _c, _r);
    if (_ch == "H") _frame = tm_thin_frame(_lv, _c, _r);
    if (_ch == "V") _frame = 1;
    if (_ch == "S") _spr = tm_spike_sprite(_lv, _c, _r);
    if (!(_ch == "G" || _ch == "H" || _ch == "S" || ord(_ch) >= 97)) _tint = c_white;
    tm_sprite(_spr, _frame, _x + tm_origin_x(_spr) - tm_pad_x(_spr), _y + tm_origin_y(_spr) - tm_pad_y(_spr), 1, 1, 0, _tint, 1);
}

// Some pictures are bigger than one square. These keep them centred and standing on the floor.
function tm_pad_x(_spr) { return (tm_wide(_spr) - CELL) / 2; }
function tm_pad_y(_spr) { return tm_tall(_spr) - CELL; }

/// Turn a letter into a real object in the play room.
function tm_spawn(_lv, _c, _r, _ch) {
    if (_ch == ".") return noone;
    var _x = _c * CELL;
    var _y = _r * CELL;
    var _mid = _x + CELL / 2;
    var _floor = _y + CELL;
    var _i = noone;
    switch (_ch) {
        case "G":
            _i = tm_make(_x, _y, 200, oGround);
            _i.image_index = tm_ground_frame(_lv, _c, _r);
            break;
        case "H":
            _i = tm_make(_x, _y, 200, oThin);
            _i.image_index = tm_thin_frame(_lv, _c, _r);
            break;
        case "S":
            _i = tm_make(_x, _y, 210, oSpike);
            _i.sprite_index = tm_spike_sprite(_lv, _c, _r);
            break;
        case "B": _i = tm_make(_x, _y, 150, oBlock); break;
        case "T": _i = tm_make(_mid, _floor, 110, oSpring); break;
        case "*": _i = tm_make(_mid, _y + CELL / 2, 100, oStar); break;
        case "L": _i = tm_make(_mid, _y + CELL / 2, 100, oHeart); break;
        case "M": _i = tm_make(_mid, _y + CELL / 2, 100, oGem); break;
        case "E": _i = tm_make(_mid, _floor, 50, oSlime); break;
        case "K": _i = tm_make(_mid, _floor, 50, oPrickle); break;
        case "Y": _i = tm_make(_mid, _floor - 8, 50, oBee); break;
        case "R": _i = tm_make(_x, _y, 150, oCrumble); break;
        case "W": _i = tm_make(_mid, _y, 140, oMover); break;
        case "V":
            _i = tm_make(_mid, _y, 140, oMover);
            _i.upright = true;
            _i.image_index = 1;
            break;
        case "Q": _i = tm_make(_x, _y, 150, oSurprise); break;
        case "N": _i = tm_make(_mid, _y + CELL / 2, 100, oKey); break;
        case "D": _i = tm_make(_x, _y, 160, oDoor); break;
        case "Z": _i = tm_make(_mid, _y + CELL / 2, 145, oCannon); break;
        case "O":
            _i = tm_make(_mid, _floor - 40, 125, oPortal);
            _i.num = instance_number(oPortal) - 1;
            break;
        case "C": _i = tm_make(_mid, _floor, 120, oCheckpoint); break;
        case "X": _i = tm_make(_mid, _floor, 120, oExit); break;
        case "P": _i = tm_make(_mid, _floor, 0, oTrouser); break;
        default:
            _i = tm_make(_mid, _floor, 300, oScenery);
            _i.sprite_index = tm_letter_sprite(_ch);
            break;
    }
    // the land takes on the colour of the sky, but heroes, enemies and treasure stay bright
    if (_i != noone && _i.depth >= 200) _i.image_blend = global.theme_tint[_lv.theme];
    return _i;
}

// ------------------------------------------------------------
//  SAVING AND SHARING
//  A level becomes one line of text, such as  TM1|My level|0|...
//  "12G" in the last part means twelve G squares in a row.
// ------------------------------------------------------------

function tm_level_to_text(_lv) {
    var _out = "";
    var _run = 0;
    var _last = "";
    for (var _r = 0; _r < _lv.rows; _r++) {
        for (var _c = 0; _c < _lv.cols; _c++) {
            var _ch = _lv.grid[_r][_c];
            if (_ch == _last) {
                _run += 1;
            } else {
                if (_run > 0) _out += (_run > 1 ? string(_run) : "") + _last;
                _last = _ch;
                _run = 1;
            }
        }
    }
    _out += (_run > 1 ? string(_run) : "") + _last;
    return "TM1|" + _lv.title + "|" + string(_lv.theme) + "|" + string(_lv.magic) + "|" + string(_lv.stars)
        + "|" + string(_lv.run_speed) + "|" + string(_lv.jump_power) + "|" + string(round(_lv.pull_down * 10))
        + "|" + (_lv.beaten ? "1" : "0") + "|" + string(_lv.cols) + "|" + _out + "|" + tm_kit_to_text(_lv.kit);
}

/// A whole number from some text, kept between two limits. Anything odd becomes the fallback.
function tm_number(_text, _low, _high, _fallback) {
    var _digits = string_digits(_text);
    if (_digits == "" || string_length(_digits) > 6) return _fallback;
    return clamp(real(_digits), _low, _high);
}

/// Turn text back into a level. Gives back undefined if the text is not a level.
function tm_level_from_text(_text) {
    _text = string_trim(_text);
    if (string_copy(_text, 1, 4) != "TM1|") return undefined;
    var _parts = string_split(_text, "|");
    var _bits = array_length(_parts);
    if (_bits != 11 && _bits != 12) return undefined;

    var _lv = tm_level_blank(tm_clean_name(_parts[1]));
    _lv.theme      = tm_number(_parts[2], 0, 3, 0);
    _lv.magic      = tm_number(_parts[3], 0, 20, 0);
    _lv.stars      = tm_number(_parts[4], 0, 50, 10);
    _lv.run_speed  = tm_number(_parts[5], 3, 12, 6);
    _lv.jump_power = tm_number(_parts[6], 10, 26, 18);
    _lv.pull_down  = tm_number(_parts[7], 3, 15, 8) / 10;
    _lv.kit        = tm_kit_from_text(_bits == 12 ? _parts[11] : "");
    _lv.beaten     = _parts[8] == "1";
    _lv.cols       = tm_number(_parts[9], MIN_COLS, MAX_COLS, 60);
    _lv.grid = [];
    for (var _r = 0; _r < _lv.rows; _r++) _lv.grid[_r] = array_create(_lv.cols, ".");

    var _data = _parts[10];
    var _size = string_length(_data);
    var _total = _lv.cols * _lv.rows;
    var _spot = 0;
    var _num = 0;
    var _starts = 0;
    var _exits = 0;
    for (var _i = 1; _i <= _size; _i++) {
        var _ch = string_char_at(_data, _i);
        if (string_digits(_ch) != "") {
            _num = min(_num * 10 + real(_ch), _total);
            continue;
        }
        if (string_pos(_ch, LEVEL_LETTERS) == 0) return undefined;
        var _count = max(_num, 1);
        _num = 0;
        if (_spot + _count > _total) return undefined;
        if (_ch == "P") _starts += _count;
        if (_ch == "X") _exits += _count;
        repeat (_count) {
            _lv.grid[_spot div _lv.cols][_spot mod _lv.cols] = _ch;
            _spot += 1;
        }
    }
    if (_spot != _total || _starts != 1 || _exits != 1) return undefined;
    return _lv;
}

/// Keep names short and free of symbols that would confuse a save.
function tm_clean_name(_text) {
    var _out = "";
    var _len = string_length(_text);
    for (var _i = 1; _i <= _len; _i++) {
        var _ch = string_char_at(_text, _i);
        var _code = ord(_ch);
        if (_code >= 32 && _code <= 126 && _ch != "|" && string_length(_out) < 20) _out += _ch;
    }
    if (string_trim(_out) == "") return "My level";
    return _out;
}

function tm_slot_file(_slot) { return "mylevel_" + string(_slot + 1) + ".txt"; }

function tm_slot_save(_slot, _lv) {
    var _f = file_text_open_write(tm_slot_file(_slot));
    file_text_write_string(_f, tm_level_to_text(_lv));
    file_text_close(_f);
}

/// Load a saved level, or undefined if the slot is empty.
function tm_slot_load(_slot) {
    if (!file_exists(tm_slot_file(_slot))) return undefined;
    var _f = file_text_open_read(tm_slot_file(_slot));
    var _text = file_text_read_string(_f);
    file_text_close(_f);
    return tm_level_from_text(_text);
}
