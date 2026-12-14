Hello

This is sunset showdown (the official name on itch.io), but we call it matrix here.

# What it is
It is a 2d simultaneous turn based prediction game, directly inspired from a game we used to play in school (matrix)
Well in person it used to be gesture based, quite similar to rock paper scissors. 

We decided to give it a new look; with cowboys and the wild west.

# Rules of the game
Both players start every round with **1 ammo**, and you can see each other's ammo at all times. Predicting your opponent is the whole game.

**Attacks**

| Move | Ammo cost | Blocked by |
|---|---|---|
| Single Shot | 1 | Single Shield |
| Double Shot | 2 | Double Shield |
| Headshot | 3 | Headshield |
| Bazooka | 5 | Nothing |

**Other moves**
- **Reload:** gain 1 ammo.
- **Shields:** free and reusable, but each one only blocks its own shot.

**Rules**
- If you get hit without the right shield, you die.
- A blocked shot still costs the ammo.
- If both players die in the same round, nothing counts and the round continues with your current ammo.
- A round ends when exactly one player dies. Ammo resets to 1 for the next round.
- If both players shoot at once, the bigger shot wins. Same shots cancel out

The opponent has the same rules as you.

# Running the game

You can directly play the game in the browser using itch.io 
HERE: https://bogey1309.itch.io/sunsetshowdown

There is also an html attached in this repo, as well as the godot files for it.

# Credits

Bogey1309: Made the buttons, labels, base code for the buttons, made an opponent which picked moves randomly (removed in the later version)

wtsucklol-rgb : Programmed the opponent CPU, implemented the GUI art across the game, made sure all the buttons and counters lined up with the rest of the UI. Made a script to  handle the dithering effect in the background. Implemented the art and music.

Aarvyan: Designed the art, including the sprites (characters, gun, bazooka, shield), background etc.

<img width="1233" height="846" alt="Screenshot 2026-12-13 201652" src="https://github.com/user-attachments/assets/c6594e9c-d5c5-4d8d-bf53-4ab19406cda1" />




