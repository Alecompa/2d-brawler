# Playtesting Fuse Cats

[Start a match](../README.md#play-a-match) · [Local multiplayer](#quick-multiplayer-pass) · [Party Night](#party-night) · [Solo Challenges](#solo-challenges) · [Arcade](#arcade) · [Network](network.md) · [Map Lab](#map-lab) · [Claw Lab](#claw-lab) · [Headless modes](headless.md) · [Field guide](field-guide.md)

## Automated checks

`./tests/run.sh only runner` includes the release packaging tests. Check a [release](design/builds.md#publish-a-release) on all three platforms. Launch Portable without Steam, then use matching Steam builds for friend invites. CI tests startup offline. Live invitations still need separate accounts.

Run these commands from the project root with Python 3 and Godot 4.7.2. The runner uses the Python standard library. Import the project in Godot once or run `godot --headless --import`. Set `GODOT` to the executable if it is outside Applications on macOS and unavailable on your PATH.

| Command | When to run | Coverage |
| --- | --- | --- |
| `./tests/run.sh` or `./tests/run.sh quick` | During edits | Gameplay, movement, combat, tricks, weapon interactions, lobbies, menus, rules, Party Night modes and presets, network snapshots and Steam admission. |
| `./tests/run.sh affected` | After a feature | Quick plus checks for changed files. Multiple areas combine without duplicates. |
| `./tests/run.sh all` | Before merging or pushing main | Runner tests, every headless and rendering suite, and all loopback sessions. Requires a display and UDP 28741. |
| `./tests/run.sh soak` | Balance changes or major releases | Full gameplay, bots, arena endurance, camera, mechanisms, replay and the [2,592-duel sweep](#weapon-drills). Retains the report. |

Quick and affected sample long simulations on Sunset Relay, Neon Canyon, Midnight Express, Flood District and Lucky Freight. Each sampled scenario keeps its original duration. Quick also checks one full arena shuffle instead of six. Full runs cover the entire map list. `soak` complements `all` and runs without a display.

### Selecting tests

- Append `--list` to preview a selection without opening Godot. On main, `affected` checks the working tree against HEAD. On a topic branch with local main it starts at the common ancestor with main. It includes staged, unstaged, deleted and untracked files. Use `./tests/run.sh affected --base HEAD~1` to include the latest commit.
- `./tests/run.sh affected code/gameplay/combat.gd` uses the listed paths in place of Git detection. Use this in a source ZIP. Combat adds bot, weapon, replay and rendering checks. Changes to shared simulation, the test infrastructure or unrecognized paths trigger full coverage. Documentation alone selects quick.
- `./tests/run.sh only movement weapon_interactions` runs named suites at full depth. Use `./tests/run.sh only rendering/claw_lab --capture` for the training arena. The existing `headless`, `graphics` and `network` modes run their entire groups. Close any running host before network tests.
- Pure checks using [suite.gd](../tests/fixtures/suite.gd) share an engine process with fresh instances. Run `./tests/run.sh only mechanisms` to isolate one. Scenes, graphics and the long arena soak run separately. The runner reports elapsed time, checks logs for script errors even on a zero exit and keeps the failed profile. A failed graphics suite reruns once for screenshots. A passing retry leaves the original failure in the report.
- `./tests/run.sh only rendering/render audio_match` checks short contact flashes, particle expiry and adaptive music. `./tests/run.sh only weapon_snapshots network` checks the wire format and live play over loopback.

### Screenshots and logs

Use `FUSE_TEST_HOME=/tmp/fuse-preview ./tests/run.sh graphics --capture` for a complete gallery. Use a dedicated test directory. For repeatable comparisons, [Capture.manual_frames](../tests/rendering/capture.gd) seeds test randomness and leaves frame timing to the suite. Live diagnostics can still vary. Without an explicit home, the runner prints the retained path for captures, failures and sweeps, and removes successful temporary profiles otherwise. Logs live under `logs-*`. Look in Godot’s Fuse Cats user data for the PNGs and `weapon-sweep.json`.

| Capture | Content |
| --- | --- |
| `cover.png`, `preview-29.png`, `preview-30.png` | Title, lobby and arena picker |
| `preview-31.png`, `preview-34.png`, `preview-9.png` | Rules, bots and podium |
| `hot-pass.png`, `pick-opening.png`, `teams-podium.png`, `presets-preview.png` | Party Night handoff, first deal, winning pair and saved setup |
| `lab-gallery.png`, `claw-hybrid.png`, `claw-range.png` | Arena gallery, Claw Lab overview and firing lane |

## Combined checks

1. Choose **Versus** and join with two different inputs. Equip different outfits, add two bots and choose a rotation that includes Midnight Express, Neon Concert and Snow Pass. Play **Expanded**, then **Original**. Check that the eight extra weapons and four tricks are only available in Expanded.
2. With the pointer, keys and a pad, open each lobby tab. Check focus after returning from Settings, then unplug a controller while editing a card. Confirm another player can still navigate. Remove the last seat. Use Up, Right and confirm to open Exit, cancel it, then use Up and confirm to return home. Repeat with WASD, arrows and a replacement pad. Verify that nobody joined. Open diagnostics, the mixer and the movement and combat editors. Adjust one value in each and reset it.
3. Repeat with a [guest](network.md) and add network delay. Compare ammo, charges, the colour of the player who gets credit, the position of moving gear and the score. Skip a replay on one screen. Both players should reach the same next round.

![Host rules for the game set, victory condition and starting kit](previews/rules.png)

The [full checks](#automated-checks) include simulated pad inputs, 189 four-bot rounds, 3,780 replay frames, combat and wardrobe snapshots, real rendering and two- and four-process UDP loopback. The default Party Night loopback checks two seats over LAN and four through Steam authentication with simulated identities over ENet. Run `FUSE_PARTY_REVERSE=1 ./tests/run.sh network` to switch transports for both sizes. All three modes use 50 ms one-way delay and 10% simulated packet loss. A separate two-process check covers rejection, retry and bot takeover.

Run `./tests/run.sh only netcode` for repeatable 83 and 100 ms round trips, both clean and with ±2 ticks of jitter and 5% loss per direction. The test drives two game scenes, sends one-tick jumps and dashes and checks host queue depth, prediction and visible remote position against the host. Tick times include both simulations and packet processing. They exclude rendering. See the [live Steam checks](design/steam-playtest.md). Use two physical controllers and separate computers for the hands-on checks.

## Party Night

Choose **Home → Party Night**. See the [field guide](field-guide.md#party-night) for controls.

1. **Hot Potato** · Try a duel on Sunset Relay and four cats on Split Summit. Slide into another cat, turn back immediately, then separate and try again. Check that the first pass keeps the fuse running and the pair cannot tag back for 0.4 seconds. With sound muted, identify the carrier during Ready and the last pass in replay.
2. **Loser’s Pick** · Set a target of three wins. Choose One Shot, spend both bullets in a duel and throw the empty guns wide. Check for a scoreless draw. Let a deal time out and check for Classic. Empty the glitch pool to skip deals. Restore the pool and confirm that a rematch begins on Classic.
3. **Teams** · Seat two humans and use **T** or controller **X** to put them on Sun. Start with two bots. Try a shot through your partner with friendly fire off, then repeat with it on. Check for one point per round win and two crowns on the winning side. Check sides after a rematch.
4. **Save a party** · Save Teams with a two-map rotation and one optional weapon disabled. Change the rules and cancel an overwrite. Restart, switch outfits, preview the slot and apply it. Confirm the saved arena order, sides and weapon pool return while each player keeps their new look. Return Home and check the previous Versus rules and rotation.
5. **LAN** · Use the same revision on separate computers. Apply a preset with a guest connected. Compare the host and guest screens during a late pass, a guest’s card choice and a team win. Disconnect a guest during Teams and check that everyone returns to Cat Select. Rejoin and check the vacant side.

## Arcade

Choose **Solo → Arcade**. Use the same profile when testing a save across launches. See the [field guide](field-guide.md#arcade) for scoring and controls.

Run `./tests/run.sh only arcade arcade_ticket arcade_crane arcade_roof arcade_shift rendering/arcade --capture` for focused checks. Automated coverage includes remapped controls, simulated disconnects, both shifts, checkpoint restores, failed saves, rank ties, both boss patterns and rendered warnings. A local integration run also checked Hot Potato with two keyboard seats and two bots, leaving Arcade mid-fight, both labs and a return to Classic.

### Open player feedback

These checks still need human feedback. For each attempt record the input device, profile or Guest, ticket number, shift, route, retries by stop, active time and total time. Note the first unclear cue and what the player expected.

- [ ] **Controller regression.** The player reported a stuck cat after Back or restart. On a physical controller, move immediately after Start, Back → re-entry, restart, retry and Save + quit → relaunch → Resume. Unplug during play and press Start on a replacement. Check movement, prompts and rumble.
- [ ] **First run.** With no coaching, can players predict the kit, read the train sign and find both boss counters? Repeat muted and with reduced impacts. Check text size, CRT legibility and warning contrast on a TV.
- [ ] **Balance and replay.** Compare first-time and returning players. Record early deaths on the train and Night Petal Pass. Can players explain their grade, find the outfit and choose between Same route and New run? Ask whether the retry allowance feels fair.
- [ ] **Audio.** On speakers and headphones, check typing, press and scanner cues against music, including after a retry, pause, manual song change and the ending.
- [ ] **Combined Solo playtest.** Compare Solo cards and record screens for profile identity, Guest wording, time units, focus, back navigation and paging. In one session run Party Night, retry a challenge, exit Arcade, visit both labs and launch Classic. Confirm records stay independent and seats, outfits and rotation return.

## Wardrobe

![Two simultaneous edits in Cat Select. P1 can equip Tabby while P2 previews the locked Live Wire outfit.](previews/wardrobe.png)

See the [unlock goals](field-guide.md#collection). Use a separate profile to test saving progress.

| Input | Open | Change category | Change item | Equip | Cancel |
| --- | --- | --- | --- | --- | --- |
| WASD | C | W / S | A / D | C | Q |
| Arrows | K | Up / Down | Left / Right | K | Slash |
| Pad | Click LS | Click LS for next or use up / down | Left / Right | A | B |
| Pointer | Wardrobe | Header arrows | Left or right half of portrait or item row | Equip | Back or right-click card |

Start on Outfit for a complete set. Mix parts without leaving the card. A locked item stays grey and shows progress. Switch category to return to the last owned choice. Voice plays a sample. Victory previews the pose. Use Profile to change local saves. Guest is temporary and each saved profile belongs to one seat at a time.

1. **Track a friend.** Give four seats the same cat and outfit with different colours. Cross at centre, slide, reverse and fire near a crown pickup. At maximum zoom out, identify each seat before and after the crossing. Repeat with follow camera and CRT. Flag the first frame where a player, weapon or warning becomes unclear.
2. **Try before earning.** Join two local profiles and a temporary Guest. Preview a locked set, back out, then equip a starter. Check keyboard, pointer and controller. Remove the middle seat and confirm the remaining players keep their looks. Restart and check saved choices.
3. **Check the gates.** Reach ten minutes of active play and 50 attacks on one saved profile. Finish the match, check the Live Wire notice and equip it in the lobby. The automated `tests/unlock_match_tests.gd` scenario starts a tick before the unlock. In a regular game verify that a replay, abandoned match and lab drill leave progress unchanged. Each completed rematch should advance the counter once.
4. **Compare machines.** With three loopback guests, equip mixed sets, contend for one colour and start a match. Compare host and guest looks during play, highlights and podium under simulated loss. Disconnect one guest before completion. Only connected saved profiles receive credit, once each. Switch a guest from WASD to arrows before leaving. Confirm their equipped look returns to the original local seat. Rejoin and check for stale gear. Repeat on separate computers when available.

## Weapon drills

Run `./tests/run.sh only sweep` for all ordered starting pairs on the original compact training fixture and Sunset Relay. The sweep keeps the original spawn distances for comparison across releases. Use `tests/claw_lab_tests.gd` for the playable lab. Save `user://weapon-sweep.json` before another run. Compare two runs with `python3 tools/weapon_report.py before.json after.json`. The JSON report lists non-mirror wins in weapon order, timeouts and median fight length in ticks. Report the seed, seats, input tick, expected ownership, actual ammo and replay for a disputed outcome. The 175 checks in `tests/weapon_interactions_tests.gd` cover specific collisions that a duel can miss.

Join with two players and open [Claw Lab](#claw-lab) with **T**. Use **V** and **K** to change the kit. For the lift, select Sunset Relay with Arena toys enabled. Press **F5** in Expanded to tune the tricks. Compare the [weapon settings](field-guide.md#expanded-arsenal) and [interaction rulings](field-guide.md#rulings).

| Playtest | What to try | What to watch |
| --- | --- | --- |
| Perfect catch | Tap **G** or pad **Y** just before the thrown blaster reaches you. Return with keyboard **F** or pad **RB**. | A late catch chimes and glitters gold. Try catching earlier for a normal throw. |
| Head stomp | Hold **Space** or pad **A** to jump straight up. Have the other player step underneath, then hold **S** or D-pad Down. | Look for a rebound and short stun. Land normally to compare. |
| Playing dead | Hold **S + E** or Down + **B** before the shot. Release Meow once it passes. | The cat stays alive, slides if moving and briefly cannot attack as it springs up. |
| Lift practice | Have a friend call the lift while you stand on the stripes. On the next attempt step right at the alarm. | The approaching car only crushes grounded cats. Try calling a lift yourself in a match. |
| Magnet practice | Aim at an armed player. Have them retreat at the tone, then stay close on a second attempt. | A broken link leaves three charges. A completed steal leaves two on the dropped Magnet. |

Equip a Boomerang Blade in Claw Lab and compare a quick tap, a half charge and a full 700 ms hold with Fire and Throw. The amber line ends in a pink return marker. At a wall or the ceiling, the marker should stop at the edge. Step away or catch the returning blade.

## Sound, replay and ammo

Mute individual channels with **F4**. Check that a close shot flattens the ears without interrupting movement. Pause, resume and return to the lobby to check the audio transitions.

- Listen for the chime break in Mango Static, the opening call in Signal Rush, the bells in Satellite Fever, the drums in Slag Hammer and the plucked melody in Lantern Run. Keep fuse ticks and the dry click audible over the music.
- Compare the crowd on Sky Market, the rail sounds on Switchyard and the turbines on Orbit Nine. Check that ambience changes when the map changes.
- Finish two rounds on different maps. On the podium choose Replay. A quick tap should leave the loop alone. Hold a direction for 0.45 seconds to step once, then release. Try both mouse targets, D-pad, shoulders and keyboard. Rematch and revisit the earlier game. Lobby clears the archive.
- Empty a Double. Listen for both shots and then the descending double click. Hold Fire through cooldown and check for silence, then press again for one dry click. Throw the empty Double, catch it and verify zero ammo. Grab a fresh pickup. Repeat with Weapons muted and on a guest.

## Arena picker

Open **Arena** from Cat Select. Switch tabs with **LB / RB**, **[ / ]** or a click. Highlight a row with up/down or the pointer. Scroll the ten-row window with the wheel or the arrows above the list. The range includes the shuffle row in match selection. The preview shows the arena at the start of the round, with light platform edges and gold moving ledges. **Arena toys** changes the preview too. Previewing a map leaves the rotation unchanged.

1. Press **A / Enter** or click Petal Pass, Switchyard and Orbit Nine. The numbers show the play order. Remove Switchyard and add it again to move it to the end.
2. Press **B / Esc** or click **Done**. Start a match and play four rounds. Expect Petal Pass, Orbit Nine, Switchyard, then Petal Pass again. Rematches restart the list at the first pick. Network guests can review the host’s list.
3. Keep one map selected to repeat it. Choose **All arenas** or remove the last pick to shuffle all 21 maps without repeats until the bag is empty.

**Solo → Map Lab** highlights the first pick or Sunset Relay when the rotation is shuffled. The pause menu changes the lab map directly and leaves the match rotation intact.

![Three numbered picks and the Petal Pass preview](previews/arena-picker.png)

## Solo Challenges

Choose **Solo → Challenges**. Use a fresh profile to test unlocks.

1. Choose a first-level stage. Preview Levels 2 and 3. Check that the action leads to the previous level. Earn silver and confirm the next lock stays closed. Earn gold, return to Rooms and check the new medal and unlocked cell. Repeat on Level 2.
2. Restart during movement, pause, shield changes and the second squad. Compare the next attempt against the ghost. Verify both results tabs and reload the same profile. Check another profile and Guest separately.
3. Seat two humans and two bots. Play Hot Potato, exit to Solo, retry a challenge, leave an Arcade fight and visit both labs. Start Classic and check the original four seats, profiles, equipment, settings and rotation.

Run `./tests/run.sh only pilot rendering/pilot sprint sprint_records challenge_routes precision --capture` with an isolated test home. The [pilot](../tests/pilot_tests.gd) checks scripted routes, medal cutoffs, unlocks, retries and restored seats. The [capture suite](../tests/rendering/pilot_tests.gd) saves locks, each medal cell, both results tabs and gameplay. See [remaining playtests](roadmap.md#check) for hands-on checks.

## Map Lab

Open **Solo → Map Lab** and choose a map. The first human takes the lab seat. Returning to the lobby restores the other local players and bots. **F6 / F7** cycle maps, **F8** restores everything and **F9** changes weapon. **Start / Esc** opens the same controls and the camera selector.

Turn **Rules → Arena toys** off to compare fixed routes. Falling onto the rails in Midnight Express is still lethal. The switch is shared with the host's **Settings → Party** page. Claw Lab’s lifts and shuttle work independently of Arena toys.

| Arena | What to try | How to counter it |
| --- | --- | --- |
| Sunset Relay | Stand on the glowing lift arrows by the outer doors. A car rises from street level, pauses at each hallway and carries you onto the roof. | Jump out early or drop through. The car retracts empty. In Expanded, its descent can crush a cat standing on the stripes. The spring still works. |
| Split Summit | Ride the centre cable car across the gap. Its drone and dispenser move with it. | Wait for the return trip or use the lower portals. |
| High Voltage | Jump from the marked fan grates for 34% more takeoff speed. | Break the cell on the same ledge. The fan stops and its arrows go dark. |
| Switchyard | Ride the freight shuttle. Hit the red bolt on either upper corner container with a weapon, slide or explosion. | Jump to another route before the deck drops. |
| Twin Peaks | Break a ramen bowl. Running through the spill forces a short skid in your travel direction. | Jump across or use the extra speed to reach the next ledge. |
| Sky Market | Land on either striped stall beside the central street. A flashing bar counts down 0.65 seconds. | Jump before it falls, or bait a pursuer onto the weakened stall. |
| Neon Canyon | Stand on one central lift to lower it and raise the opposite lift. | Occupy both to bring them back to level. Use Follow camera for a close view. |
| Petal Pass | Hit the red and gold seal to break the middle of the lower crossbeam. | The upper lintel and the two side approaches remain walkable. |
| Cinder Pit | Watch for a flashing warning. Cross above a jet during its burst to launch upward. The sides alternate. | Break the upper cell on that side to leave a smoking vent. |
| Orbit Nine | Jump through the beacons. Gravity in the blue zone falls to 43% for cats, arrows, explosives and thrown weapons. | Fast-fall to shorten the arc or aim from outside the zone. |
| Midnight Express | Run together to pan, then split up to zoom out. Chevrons on both catwalks warn for 1.5 seconds before the LOW sign sweeps the roof. Both ends drop onto lethal rails even with toys off. | Slide, drop to the running board or wait on a high catwalk. |
| Neon Concert | Speakers move on beat four. Raised DJ paws give two seconds of warning before both bottom vents ignite for 0.3 seconds. | Jump just before ignition, step off the stripes or ride a speaker. |
| Skyhook Construction | Board the yellow girder at the left dock. Follow the dotted line as the crane travels. | Jump off mid-crossing or take the fixed steps. |
| Frozen Harbour | Stand on the middle floe below the neon icebreaker until it cracks and drops after 0.85 seconds. | Escape to the quay or climb from the shelf below. |
| Storm Tower | The spark travels along the green strip before a shock at three seconds and every five seconds thereafter. | Jump or stand on a pink platform at discharge. |
| Flood District | Grates sink at 2 and 2.8 seconds. Submerged cats and projectiles feel 43% gravity. The air meter empties in 2.5 seconds, causing a knockout. | Jump from the bottom shelf to refill your air as soon as your torso clears the water. Land on the side steps. |
| Rain Relay | Water pours off both inner balcony edges. Crossing either fall cuts horizontal travel to 45% without changing jump height. | Race a second cat on the dry lower route. Speed returns as soon as you leave the water. |
| Snow Pass | A loaded bridge sags for 0.9 seconds before it sheds. | Jump to the steps or recover below. |
| Eruption Pit | The raft rises 210 units. Two pairs of lava bombs arc to the marked inner and outer ledges. Flight and impact are lethal. | Ride the centre. Wait a quarter of a second after impact for a splash to cool before landing. |
| Dark Orbit | Watch the ringed planet approach. Asteroids hit the two flashing bridges at 3 and 4.25 seconds, knocking out riders. A direct hit in the air is lethal too. | Run out to the fixed pads. Each bridge returns four seconds after its impact. The next nine-second pass reverses the order. |
| Lucky Freight | Race for the two striped bays before the backup guns arrive four seconds in. Throw a box at a wall for a close drop or arc it over a rival. | Catch a flying box with Grab or steal the prize after impact. Neither the box nor its opening burst damages players. |

Flood grates follow the tide. Other broken sections lose collision immediately and return after four simulation seconds. Dotted lights show where the floor will return. The associated dispenser disappears with the floor. Restored sections can be broken again.

[See all 21 arenas](previews/arenas.png) in rotation order.

Select **Lucky Freight** solo. Use **F9** to equip a Boomerang Blade and **F8** to reset the bays. Compare **Arena toys** on and off. Check the two bays in both game sets. In Expanded, try the opening boxes on Switchyard and Sky Market as well. After the first grab those stations revert to ordinary crowns.

## Bot drills

- Set a Blaster starting kit and fire along a long platform. Try one shot, a follow-up and a shot above the cat. Chill reacts later and needs more time between dodges. Normal and Fierce can slide when running with room to stop. Fierce can also return shots with a bat. Try a ricochet that comes back at its owner.
- Loop Split Summit, Switchyard and Orbit Nine with respawns enabled. Lure a bot across a gap, then break a platform or wait for the shuttle to move. Watch for braking, steering toward a surviving ledge and a recovery dash if one remains. Repeat with dash disabled. A knockback or a collapsing floor can still send a bot over the edge.

## Headless modes

Run many bot-only matches for balance with `godot --headless --path . -- --bot-matches --matches 100`, or let a script or agent play the real game in lockstep with `python3 tools/fuse_agent.py launch`. The [headless guide](headless.md) covers options, reports and the agent commands. `./tests/run.sh only bot_matches agent rendering/agent` checks both modes.

## Replays

Every match is saved as `user://replays/NNNN_date.fuse`: positions, buttons and events, no video. A minute takes about 80 KB. The newest 60 are kept, and older ones too if they hold a mark.

1. On the home screen choose **Replays**. **Load file** opens any `.fuse` file, for example one from a friend. The newest matches of this computer are listed below it. Dropping a file on the window works too.
2. **Space / A** pauses. Left and right step two seconds, or one tick while paused. Up and down change the speed. **[ ]** or **LB / RB** change the round. The mouse moves along the timeline. **K / Select** hides the buttons at the top.
3. To talk about a moment, quote the replay, the round and the time at the bottom. Or press **M / Y** to **mark** it. Playback stops and the moment gets a number that stays in the file. **X** goes from mark to mark.

`FuseCats.x86_64 -- --watch FILE --round 3 --at 14.2` starts at a moment. `FILE` can also be a replay number or `latest`.

`./tests/run.sh only recording rendering/duel` compares a replay with the real match. [Read one as text](headless.md#replay).

## Duel rules

Start a Versus match and open the tuning panel with **Tab** or **Select**, then the **Duel** tab with **LB / RB**. Switch single rules off to compare. **ALL OFF** restores the earlier game. Try these:

1. Throw a gun at an armed rival, then a katana. Lay a gun down with Down and Y.
2. Jump, press jump again and hold it. Shoot upwards while gliding.
3. Hold LB and walk backwards while shooting. Then run and press Down, and dive with Down held to land in a faster slide.
4. Dive on a head. The victim gets up with jump.
5. Knock out the last rival, then die while WIN burns. The round is a draw.
6. Watch a bot cross your line. It should not fire at once.

## Quick multiplayer pass

1. Join with a pad and press **Y**. Set **Add bot** to Chill, confirm, then repeat with Normal and Fierce. Change a bot by highlighting its row and pressing left/right. Try removing the middle bot. The others should keep their levels. Chill holds the ledge for roughly 2–3 seconds and takes local gear if available. Try approaching it on a long platform with room to back away. Normal pursues right away. Against Fierce, try firing a level shot into a bat, throwing a weapon or leaving a bomb at its feet. Watch for returns, catches and jumps. With a ranged weapon it can step back between attacks.
2. Use **LB / RB** to move from Bots to Arena, Rules, Settings and Network. Confirm the other pad can still edit its own card after you return. In **Settings → Button mapping**, assign an occupied button and verify the swapped action in **Controller guide**.
3. Pick Split Summit or Switchyard and race for the crown on the moving platform. Each arena has four spawn pickups and one to four additional stations. Box platforms take **15** seconds to refill. Ordinary pickups return after **8** simulation seconds, crowned pickups after **12**, vending stock after **10**. Drops keep their remaining ammo. Claw Lab keeps its full rack and **4** second refill.
4. Check the themed pools on Petal Pass (Bow and Katana), Cinder Pit (Bomb and Sticky) and Orbit Nine (Ricochet and Grapple). One Shot clears floor gear. Sword Night replaces the normal rotation with blades.
5. Set **First to 1**. Win twice with one cat, then once with another. The podium should show three matches, a streak of one for the new champion and two wins for the first cat. Return to the lobby and start a fresh series.
6. Repeat with a [network guest](network.md). Compare the host and guest scores, missing platforms and moving gear. The final replay is recorded locally.

![Choose a difficulty for the next bot or adjust a seated bot](previews/bots.png)

## Debug text

Open **Tuning → Debug text** or **Settings → Display → Debug text**. These local switches start off. Toggle any combination and close the menu to inspect the match.

| Switch | What to check |
| --- | --- |
| Frame rate | Rendered FPS and configured physics rate. The game simulates at 120 Hz. |
| Network stats | Build, transport, per-guest ping, estimated uplink and downlink loss, RTT jitter, receive rate and gaps. Tap **Select / Tab** during network play for a simpler list. See [network diagnostics](network.md#network-diagnostics). |
| Simulation | Elapsed round time, zoom percentage, active shots and sparks. |
| Inputs | Per-seat action bits in order of left, right, up, down, jump, grab, fire, dash, throw and meow. A dot means released. |

Press controller **Back** to open tuning, then use **LB / RB** to cycle Tuning, Combat, Movement and Camera. Up/down selects a row, left/right adjusts it and **A** activates a button or toggles a feature in the movement and combat panels. **B** closes the panel. Pause first to freeze play.

## Claw Lab

![The three racks, vertical routes and cyan range in full-map view](previews/claw-lab.png)

The underground lab spans 960 × 540 art pixels. Open **Solo → Claw Lab** and choose an input. For group play, join up to four seats in **Versus**, including bots or [LAN guests](network.md). The host presses **T** or controller **X** in Cat Select.

| Route | What to try |
| --- | --- |
| Armory | Shoot the opening plate. Jump up through Basics, Tools and Power. Take a weapon, then return to the same spot after 1.5 seconds for a fresh one. |
| Range | Stand still on the spawn deck and press Down + Jump. Shoot past the moving pink plates to the red end plate. Turn around and try the other side. Hold Jump to land on a cyan step, then jump again to return. |
| Shaft | Ride the two counter-moving lifts, dash to a side wall and climb the zigzag ledges. Cross the moving shuttle above the Power rack. |
| Shared screen | Split up between the top platform and the range. Check that the camera keeps everyone visible. Shoot two different plates and compare individual hit counts across machines. |

**Pause → Lab camera** switches between Follow and Full map. Follow opens up below the armory. With a single cat it looks down the lane in the direction you face. **F8** resets the lab. **F9** and **Shift + F9** cycle the first player's weapon unless F9 is bound to an action. The host controls shortcuts and pause options in network play. The [field guide](field-guide.md#claw-lab) covers scoring and refills.

With one local seat, try **Pause → Partner**. Pick **Dummy** for a stationary armed cat, **Pitch** to catch thrown blasters, or **Fire** for deflections and slides. Changing partner restarts the drill with your selected weapon. Choose **Off** to practise climbing alone.

### Training controls

Eliminated cats return on the next 120 Hz tick. The HUD tracks individual target hits. Match scores stay at zero. Pause and select **Lobby** to leave.

| Drill | What to try |
| --- | --- |
| Glide gap | Jump from an upper ledge, press jump again near the top and hold it to float across. Bullets can still hit you. |
| Wall route | Hold toward either striped boundary as you fall. Grip slows the descent briefly. Jump against the wall to launch away. |
| Slide jump | Move along the base and press Down to slide under level shots. A tap lasts about a quarter second. Hold Down to slide on until the speed is gone. After 0.3 seconds the next slide gets a fresh push. Jump during the slide and keep steering forward to carry speed. From a normal stance, down and jump together still drop through a ledge. |
| Fast fall | Hold down as you reach the top of a jump to dive to the next ledge. Keep it held while you move and the landing becomes a slide, faster than one from a run. |
| Recoil | Pick up Scatter or select it with Kit. Jump and fire away from your destination. Blaster and Bow have lighter kicks. Bomb throws have none. |

### Movement editor

Open **F5** or **F1 → Move**. Click a name to toggle its feature. Related speed and duration rows share their switch. Drag a bar or scroll for fine steps. **Reset** restores all movement defaults, **Train** restarts Claw Lab and **<>** moves the editor to the other side. The editor stays live during play. Pause first to adjust without action continuing.

On a controller, press **Back → Y**, select rows with up/down, adjust with left/right, toggle with **A** and close with **B**. Only the controller operating the editor is reserved. Other local players, bots and guests can keep moving. Button prompts follow the latest input.

Speeds use simulation units per second and durations use milliseconds. **Carry** reduces air braking above run speed while steering forward. **Recoil** scales gun kick. **Echoes**, **Dust** and **Squash** control dash silhouettes, landing particles and the landing pose. Use the main tuning page for run speed, jump, gravity, run acceleration, coyote time and input buffering. Run accel applies on the ground and in the air. Letting go stops a cat at 83% of that rate and steering the other way brakes at 2.6 times the rate. Changes last for the session.

## Combat

Open Claw Lab with **T**. Press **V** or, in local play, controller **Back → RB** to open Combat. Click a feature name to toggle it, drag or scroll its bar, or use the D-pad and **A**. Click the kit name or press **K** or controller **Y** to cycle the starting weapon. This restarts the current round with the same kit for every seat. From the lobby it sets the next starting kit. **Reset** restores combat tuning. Use **F5** for recoil strength and **Tab** for shot speed, standard bomb fuse and blast radius.

| Weapon | Try this |
| --- | --- |
| Double | Fire twice in quick succession. Jump and aim backwards to cross the central gap. Double % changes spread. |
| Ricochet | Shoot at a side wall, then slide to dodge the return. After its first bounce a round can hit its shooter. The default limit is three bounces. |
| Katana | Face the shooter and slash just before a bullet reaches you. The forward arc slices bullets and arrows. Aim up for a rising lunge. |
| Bat | Swing into an incoming shot, thrown weapon or grenade to return it. Knock a rival into the side wall within 450 ms for an elimination. |
| Sticky | Fire at a cat, wall, platform or pickup. A trapped pickup transfers the grenade to the cat grabbing it. Watch the flash speed up as the fuse runs down. |
| Grapple | Hold fire toward a wall or aim up at a ledge to reel in. Release to detach. Aim at a distant pickup to bring it to your feet, then grab it. The hook uses the weapon slot. |

**Throw** with F, O or controller RB to send your loaded weapon spinning. A direct hit knocks out a cat. Retrieve it with its remaining ammo. Fire with a bomb to light its fuse. Throwing the weapon passes the unlit pickup instead.

**Grab** with G, semicolon or controller Y just before a thrown weapon arrives. The default catch window is 125 ms. Grab beside an armed rival to steal their weapon. A 420 ms cooldown prevents an immediate steal back. Catching has priority over nearby loot.

**Feedback** includes coloured sparks on contact, bouncing shell casings, sparks pushed by blasts, blinking fuses and floating knockout ghosts. Sparks % adjusts the burst count. In competitive rounds the final elimination locks the score and the host advances the scene at 25% speed for 450 ms by default. Slow ms adjusts the duration and Time % the speed. Training skips the finish.

## Match controls

- **F1** opens host tuning. **Tab** or controller Back also opens tuning in local play. During network play they toggle connection quality instead. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawn** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. Use **Restart** to reset the current arena. Use **Next** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. Turn on **Debug text → Inputs** to check actions.
- With **Ghost cats** on, fly after a knockout. Grab toggles spectating, Jump changes the followed player and Fire sends a heart. Enable **Ghost nudges** to bump loose gear with the emote. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. Choose **Lobby** from Pause or the podium to leave. Test that **L** stays on either screen and **B** resumes from Pause without leaving the match. **F4** opens the audio mixer. Use arrows to adjust levels or **Enter** to skip tracks. **M** toggles sound. **F11** toggles fullscreen.

## Camera and larger arenas

Press **F3** to open or close the camera panel. The host and local players can also select **F1 → Camera**. Use the mouse to drag sliders or scroll over them. Settings last until you quit. **Reset** restores the dynamic defaults. Guests can tune their own view with F3 without changing the host's settings.

**Dynamic** follows the living fighters, pulling back faster than it zooms in. **Fixed** centers the entire arena. Seventeen layouts fill the screen at 100%. Sky Market and Midnight Express fit at 67%, and Neon Canyon at 50%. HUD text, player tags and menus stay the same size. Use **Medium** or **Large** to start that stage immediately with the current roster or reset the current round there. Only the host or local game can change maps. To explore alone, enter Map Lab and use the pause menu to switch cameras.

| Arena | Size in art pixels | Layout |
| --- | --- | --- |
| Midnight Express | 480 × 270 | Full locomotive, tail and lethal rails at both ends |
| Sky Market | 480 × 270 | Suspended stalls, central high route and continuous street |
| Neon Canyon | 640 × 360 | Two towers, a suspended bridge and a gap in the lower floor |

**Max zoom** limits the close view. The camera zooms in quarter steps, and a small adjustment may keep the same level. Each step is rounded down to whole display pixels so sprites keep their shape at every window size. At 4×, 8× and 12× scale (720p, 1440p and 4K) nothing is rounded and the framing is identical. At 5× or 6× a close-up shows slightly more of the arena, for example 1.2× instead of 1.25×. **Margin** leaves room around players. **Dead zone** ignores small position changes. Higher **Pan speed** and **Zoom speed** respond faster. **Jump lead** adds upward framing during ascent. Set **Parallax** to 0 to lock the skyline. The camera can widen immediately to keep a respawning or fast-moving cat in view.

## Pixel rendering

The HUD, controls and lobby use a 320 × 180 grid. The default 1280 × 720 window displays each UI pixel as a 4 × 4 block. The arena is drawn on a single native pixel grid before zooming. During fractional zoom, only display pixels crossing a sprite pixel boundary blend adjacent colors. The camera locks the origin to whole display pixels at settled integer scales. Godot uses integer scaling and centers the picture with borders when the window is between sizes. Try 960 × 540, 1280 × 720 or 1920 × 1080 for an exact fit.

Movement and collision use four simulation units per art pixel and each arena supplies its own bounds. Each rendered frame interpolates the last two physics samples for players and shots, then rounds once to the nearest art pixel. Animation follows distance travelled. The tuning sliders also accept mouse wheel steps for fine adjustments.

## CRT display

Press **C** to toggle the CRT shader. It starts off. It adds glass curvature, scanlines, an RGB mask, softened highlights and darker rounded edges. At smaller window sizes the mask and scanlines fade to reduce interference. The effect runs after the camera scales the arena.

[Back to the README](../README.md)
