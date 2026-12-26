scroll = 0;
depth = 100;
page = global.story_num div 8;
wipe = -1;   // which saved level we are asking about deleting

// read the saved levels once, not every frame
mine = [];
for (var _i = 0; _i < MY_SLOTS; _i++) mine[_i] = tm_slot_load(_i);
