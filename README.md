# Tigey's Adventure

A rainforest adventure.

A GBC-era style platformer starring Tigey. Built in Godot 4.3, all builds run in the cloud on GitHub.

## START HERE: playtest in your browser (Mac, PC or iPhone)

**Playtest link (always the newest version):** https://stevenmelin.github.io/tigeysadventure/

Every time a change is pushed, GitHub rebuilds the game in about 3-5 minutes. The page checks for a newer build each time it opens and each time you come back to it, and updates itself, so you never need a different link. The build code appears in the bottom corner (sideways) or the bottom of the control panel (upright).

### One-time setup (only needed once)
1. Open https://github.com/stevenmelin/tigeysadventure/settings/pages
2. Under **Build and deployment → Source**, choose **Deploy from a branch**.
3. Pick branch **gh-pages**, folder **/ (root)**, and click **Save**. The link works about a minute later.

Note: GitHub only hosts Pages for a **private** repo on a paid plan (GitHub Pro or higher). On a free plan, either make the repo public, or use itch.io below.

### Option: itch.io playtest page (works with a private repo, can be password-protected)
1. On itch.io, create a new project (Kind of project: **HTML**), leave it as a draft or restricted with a password, and save it.
2. Get an API key at https://itch.io/user/settings/api-keys.
3. In this repo's **Settings → Secrets and variables → Actions**, add secret **BUTLER_API_KEY** (the key) and variable **ITCH_GAME** (for example `yourname/tigeys-adventure`).
4. After the next push, set the uploaded **web** file to "This file will be played in the browser" on the itch.io edit page (one time only).

## Voices
Recorded by Steven and his kids:
- Game start: Tigey introduces himself, then Ellie (both pitched up). On the web this starts with your first tap.
- Big Teddy speaks when the boss fight starts (pitched down and slowed).
- When Jessica is freed and reaches Tigey, he sings "Oh Jessica".

## Music & sound
- Level: *Sunny Platforming* (SAGA II)
- Boss: *The Big Baddie* (SAGA III)
- Jessica saved: *Retro Victory* stinger (SAGA IV)
- 19 sound effects picked from the Pixel SFX Complete Collection v2.1 and leveled to match each other.

Sound starts after your first tap. The speaker icon in the top-right corner (or the M key) turns all sound on or off, and the game remembers your choice. On iPhone the game plays sound even with the silent switch on, like a music app does.

## Controls

| Action | Keyboard | Gamepad | Phone (on-screen) |
|---|---|---|---|
| Walk | ← → or A D | D-pad / left stick | ◀ ▶ |
| Crouch, then crawl | ↓ or S | Down | ▼ |
| Look up / aim a buddy throw high | ↑ or W | Up | ▲ |
| Jump (hold for higher) | Z, Space or K | Right face button | **A** |
| Attack / pick up / throw crate (low while crouched) | X or J | Bottom face button | **B** |
| Swap leader ⇄ buddy | C, Shift or L | Left face button, RB or Select | **X** or **SELECT** |
| Buddy up, press again to throw | V or I | Top face button or LB | **Y** |
| Menu | Esc or Tab | Start | **START** |

Down + A drops through a soft ledge. With a controller connected the on-screen buttons hide; touch the screen to get them back.

Phone upright: picture on top, buttons below. Sideways: the picture fills the whole screen and see-through buttons sit on top of it. iPhone Safari keeps its own bars; Share > Add to Home Screen opens the game without them.

**Buddy throws and crawling are required:** every main level has a high ledge with a yellow Y sign (throw the buddy up, the hero follows) and a log to crawl under. `tools/levels/levels.py` proves that no main level can be finished without both.

**Five save files:** title screen or pause menu > FILE. Friends, hearts, levels, bones and the checkpoint belong to the file. Each file can have a name of up to 20 letters, typed on the fluffy keyboard (`scripts/fluffy.gd`, letters from `models/woolly/letters.py`).

**The board game** (title screen or pause menu): three boards made from kids' drawings, 1 to 4 players on one phone or against the toys. Tap the wheel to spin. `scripts/board.gd` holds the boards and the rules; the toys are sculpted in `models/woolly/board.py`.

**Treehouse Park** (world map, 1-P): a playground level from the same drawings, with swings you can ride and slides (press Down at the top).

## What's in the demo
- **Tigey + Ellie (Donkey Kong Country style):** the one you control leads and the other follows. Getting hit knocks the leader away and the follower takes over. Get hit with only one left and it's game over. Swap any time with SWAP.
- **Tigey** punches: short range, and smashes rocks. **Ellie** spits water at long range, and she lifts small rocks with her trunk (press B next to one), then throws them at enemies. They shatter and drop their bones. Boulders are too heavy for her.
- **Bone shop:** tap the bone counter (top-left), or press P / Enter / gamepad Start. Bones and upgrades reset to zero when you die (or restart), so each run starts fresh.
  - **Zap Ball** (Ellie, 4 bones): electric spit, faster, 2x damage.
  - **Flame Punch** (Tigey, 4 bones): fire fist, 2x damage, so boulders break in 2 punches.
  - **Shield** (both, 6 bones): each buddy takes 2 hits before being knocked away. A blue ring shows while the shield is up, and it comes back when a buddy rejoins from a crate.
  - On a phone, tap an item once to select it and again to buy it. With buttons: left/right to choose, A to buy, B to close.
- **Pause menu:** tap the **II** button (top-right), or press Esc / Tab / gamepad Start. Options: Resume, Bone Shop, Sound on/off, Restart Level (asks twice; restarting also resets bones and upgrades).
- **Leaving the app:** the game opens the pause menu and goes silent when you leave the web app (home screen, app switcher, lock).
- **Buddy crates:** walk into one and press attack to pick it up, then press attack again to throw it. When it smashes, whichever buddy is missing jumps out. Thrown crates also hurt enemies and crack rocks.
- **Rocks** crack and shatter: small rocks take 1 punch, boulders take 3. Each hides 0-3 **bones** to collect (counter at top left).
- **Irritated bunnies** hop at you. Two hits defeat one.
- **Boss: Big Teddy** guards the end of the level with **Jessica the bunny** locked in a cage. He stomps toward you, crouches, and leaps high at you, so you can run under him. He gets faster when he's half beaten. 9 hits beats him, the cage breaks, and Jessica is saved.
- **Boss arena extras:** crates and barrels lie around the arena. Pick one up with B and throw it at Big Teddy (each hit counts). Barrels roll along the ground. Every time Big Teddy lands a stomp, a new barrel falls from the sky if fewer than 2 are left.
- **Boss checkpoint:** once you reach Big Teddy, dying restarts you at the start of the boss fight with both buddies, not at the start of the level.
- Falling in the pit costs your leader and puts you back on safe ground.

## For the programmer
- `tools/make_art.py` draws every sprite in code (original pixel art; Pillow needed). Re-run it after changing art.
- `tools/audit.py` is a static check with no installs needed. CI runs it first.
- `scripts/autotest.gd` is a robot playtester. CI runs `godot --headless -- --autotest` and fails the build unless every mechanic works: rock and boulder break, punch and water defeat bunnies, swap works, a thrown crate brings the buddy back, Big Teddy goes down and Jessica is freed. Add `--touch` to show the phone buttons on a desktop.
- Audio: Steven's own music and SFX live in `audio/` (where each one came from is listed in `audio/SOURCES_music.txt` and `audio/SOURCES_sfx.txt`). `main.gd → play_sfx(name)` plays the sound for jump, punch, spit, hit, clink, rock_break, bone, pick_up, throw, crate_break, buddy_join, swap, hurt, defeat, boss_intro, boss_hit, boss_land, boss_defeat, died and win. To swap a sound, replace its .ogg in `audio/sfx/` and keep the same file name.
