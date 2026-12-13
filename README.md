# Tigey's Adventure

A GBC-era style platformer starring Tigey. Built in Godot 4.3, all builds run in the cloud on GitHub.

## START HERE: playtest in your browser (Mac, PC or iPhone)

**Playtest link:** https://stevenmelin.github.io/tigeysadventure/

Every time a change is pushed, GitHub rebuilds the game and updates that link in about 3-5 minutes. Refresh the page to get the newest version.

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

## Controls

| Action | Keyboard | Gamepad | iPhone (on-screen) |
|---|---|---|---|
| Walk | ← → or A D | D-pad / left stick | ◀ ▶ buttons |
| Jump (hold for higher) | Z, Space, ↑ or W | A | **A** button |
| Punch | X, J or C | X or B | **B** button |

On iPhone, tap the game once first so it can take touch input. Turn the phone sideways for a bigger picture.

## What's in the demo
- Tigey walks, jumps (tap = short hop, hold = full jump) and punches, on the ground or in mid-air.
- Small grey rocks break with one punch. Big boulders are solid: jump on them. Punching one just makes it shake.
- Irritated bunnies hop around their spot and hop at Tigey when he gets close. Two punches defeat one. Touching one costs a heart.
- 3 hearts. Falling into the pit costs a heart and puts you back on safe ground. Reach the star to finish the demo.

## For the programmer
- `tools/make_art.py` draws every sprite in code (original pixel art; Pillow needed). Re-run it after changing art.
- `tools/audit.py` is a static check with no installs needed. CI runs it first.
- `scripts/autotest.gd` is a robot playtester. CI runs `godot --headless -- --autotest` and fails the build unless the rock breaks, a bunny is defeated and the boulder is cleared.
- Sound hook: `main.gd → play_sfx_hook(name)` is called for jump, punch, hit, rock_break, clink, hurt, defeat and win. That's where music and SFX plug in.
