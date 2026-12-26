# Trouser & Minx

A remake of a college game, built in GameMaker. Trouser runs, jumps and throws stars. Minx, the magic cat, is your mouse or finger: drag the blue blocks and draw purple ones. Get stuck and you can stop the action and build your own way through. There are 16 levels, and a builder for making your own.

## Open it in GameMaker

1. Install GameMaker (free) from https://gamemaker.io
2. Open `TrouserAndMinx/TrouserAndMinx.yyp`
3. Press **F5** to play

## Controls

| | Computer | Phone |
|---|---|---|
| Run | Arrow keys, or A and D | Left and right buttons |
| Jump | Space, Up or W | Green arrow button |
| Dash | Shift or C | Blue button |
| Climb a wall | Push into it and jump | Push into it and jump |
| Throw a star | X or F | Orange star button |
| Move a blue block | Drag it with the mouse | Drag it with a finger |
| Draw a purple block | Click an empty space (levels with magic only) | Touch an empty space |
| Build your own way | Click Build, or press B | Build button |
| Pause | Esc or P | II button |

One child can be Trouser on the keyboard while another is Minx on the mouse.

## Build while you play

Most levels give you a small kit of pieces. Press **Build** and everything stops. Tap a square to place a block, platform or spring, tap it again to take it back, then press **Carry on**. If you fall, the pieces go back in your kit. In the level builder, the **Kit** button sets what players get.

## Three stars

Every level has three stars to earn: finish it, collect every gem, and never get hurt. Your best time is kept too.

## Pieces in the level builder

Ground, thin platforms, blue blocks, moving platforms (sideways, or up and down), cracked blocks that fall when you stand on them, springs, spikes, keys and locked doors, portals, surprise boxes to bump, cannons, checkpoints, stars, hearts, gems, scenery, and three enemies:

- **Slime**: jump on it, throw a star, or dash through it
- **Bee**: the same, and it bounces you higher if you hold jump
- **Prickle**: only a star can stop it

## Good first things to change

- `scr_config`: the numbers that make the game feel right, such as how fast a dash is or how hard the spring throws you
- `scr_build`: how building while you play works
- `scr_story_levels`: the story levels, drawn as rows of letters (the key is at the top of `scr_config`)
- **Rules** in the level builder: each slider shows the line of code it changes

## Swapping the pictures

Every picture is a sprite in the `Sprites` folder of the project. Open one in GameMaker, choose Import, and pick a new image of the same size. They are drawn at double size so they stay sharp, and the game shrinks them. The same pictures are gathered into sheets in `spritesheets/`.

## What else is here

- `web/index.html`: the same game code turned into a web page, so it can be played in a phone or computer browser
- `tools/app/`: wraps the web page as an Android app. The signing key is not kept here
- `tools/`: the scripts that made the pictures, sounds and web page, for grown-ups who are curious
- `licences/`: the lettering is the Fredoka font, used under the SIL Open Font Licence

The pictures, sounds and music were made for this project.
