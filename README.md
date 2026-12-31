# Big Z's and Little D's Funtime Adventures

**Level 1 · Shell Cove**

Zarah (Big Z) and Daisy (Little D) are on the hunt for seven golden scallop shells. Run through the shells in any order. The dog you're steering picks them up, and both dogs share the count. The other dog follows you. Try kicking the striped ball or jumping onto a sandcastle.

## Play

Double-click `publish.html` in the project folder and open it in a WebGPU-capable browser such as Chrome or Edge. This is a local single-player game for a keyboard. The standalone file is generated and ignored by Git.

| Control | Action |
| --- | --- |
| Enter | Start a relaxed hunt or replay after the result |
| T | Start a 60-second Tide Race from the menu |
| Q | Swap dogs on the menu or at any time during the hunt |
| WASD or arrows | Run in the direction shown on screen |
| Space | Jump, hold for a higher leap |
| R | Restart with the current dog and mode |
| Esc | Return to the menu |
| M | Toggle sound |

After the instructions fade, the mini-map shows the remaining shells in gold and your dog in pink. The top of the map is straight ahead.

## Work on the game

Use the [ORC BLOOD](https://github.com/TheOrcDev/orc-blood) checkout beside this folder and Node 22 or newer. The project was built with ORC BLOOD 0.11.0, commit `87d5b6beb6d1`. The CLI selects Blood 0.0.26. From the game directory, run these commands separately.

```sh
node ../orc-blood/cli/orc.mjs doctor
node ../orc-blood/cli/orc.mjs open
```

Stop the development session with Ctrl+C before running another engine command.

```sh
node ../orc-blood/cli/orc.mjs check
node ../orc-blood/cli/orc.mjs play switch win lose
node ../orc-blood/cli/orc.mjs see win --at 7s --size 1440x810
node ../orc-blood/cli/orc.mjs publish --one-file
```

The game rules are in `game/game.blood`, scenery in `game/beach.blood` and `game/mesh.blood`, and controls on screen in `game/hud.blood`. The three replay scripts cover switching, a race win, and timeout followed by a restart.

## Trails and session logs

This repo uses [Entire](https://entire.com). Each branch of work gets a trail, which holds its plan, reviews and merge gates. The gates only apply to a pull request whose branch has an open trail, so create one from the branch if Entire hasn't already:

```sh
entire trail list --project gh/petercr --repo gh/petercr/BigZs-and-LittleDs-funtime-adventures
entire trail create --title "What this branch does"
```

Entire also records AI coding sessions, and the logs contain whole conversations. Because this repo is public, `checkpoint_remote` in `.entire/settings.json` sends them to a separate repo, `petercr/BigZs-and-LittleDs-funtime-adventures-checkpoints`, when you push. Keep that setting.

That repo must stay private. The settings file only names it; its visibility is set on GitHub. To check it, run this with an account that has access, and expect `PRIVATE`:

```sh
gh repo view petercr/BigZs-and-LittleDs-funtime-adventures-checkpoints --json visibility --jq .visibility
```

## Rebuild the art

The sculpt files under `models/` generate the GLBs in `assets/`. The dog models share a skeleton, gait and fur functions in `models/dogs.blood`. Each dog's markings, head shape, tail and accessories are defined in its own file. The original photographs are unnecessary for rebuilding.

```sh
node ../orc-blood/cli/orc.mjs make zarah --triangles 24000 --size 2048
node ../orc-blood/cli/orc.mjs make daisy --triangles 24000 --size 2048
node ../orc-blood/cli/orc.mjs make scallop --triangles 2800 --size 512
node ../orc-blood/cli/orc.mjs make castle --triangles 7200 --size 768
```

Rebuild both dogs after changing their shared model code. See [credits](CREDITS.md) for the scenery, effects and font.
