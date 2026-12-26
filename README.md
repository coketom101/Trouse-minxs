# Trouser & Minx

A remake of a college game, built in GameMaker. Trouser runs, jumps and throws stars. Minx, the magic cat, is your mouse or finger: drag the blue blocks and draw purple ones. Then build levels of your own.

## Open it in GameMaker

1. Install GameMaker (free) from https://gamemaker.io
2. Open `TrouserAndMinx/TrouserAndMinx.yyp`
3. Press **F5** to play

## Controls

| | Computer | Phone |
|---|---|---|
| Run | Arrow keys, or A and D | Left and right buttons |
| Jump | Space, Up or W | Green arrow button |
| Throw a star | X or F | Orange star button |
| Move a blue block | Drag it with the mouse | Drag it with a finger |
| Draw a purple block | Click an empty space (levels with magic only) | Touch an empty space |
| Pause | Esc or P | II button |

One child can be Trouser on the keyboard while another is Minx on the mouse.

## Good first things to change

- `scr_config`: the numbers that make the game feel right, such as how hard the spring throws you
- `scr_story_levels`: the story levels, drawn as rows of letters
- **Rules** in the level builder: each slider shows the line of code it changes

## Swapping the pictures

Every picture is a sprite in the `Sprites` folder of the project. Open one in GameMaker, choose Import, and pick a new image of the same size. The same pictures are gathered into sheets in `spritesheets/`.

## What else is here

- `web/index.html`: the same game code turned into a web page, so it can be played in a phone or computer browser
- `licences/`: the lettering is the Fredoka font, used under the SIL Open Font Licence

The pictures, sounds and music were made for this project.
