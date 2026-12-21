# Playtesting Fuse Cats

## Quick start

Launch [Review Phase 4.command](../Review%20Phase%204.command) on macOS and open the [local dashboard](http://127.0.0.1:8744/). Choose **Playtest** and select **One round** for a quick finish, **Lobby** for normal joining or **Five rounds** for the soundtrack tour. Press **Space**, **2** or controller **A** at the title. The tour and single round add three bots automatically.

With Godot on your PATH, run `godot --path . --script tools/phase4_match.gd -- --one-round`. Replace `--one-round` with `--lobby` or omit both trailing arguments for the tour. Use `godot --path .` for standard preferences.

## Phase 6 wardrobe drills

**Phase 6 is complete.** All eight outfits and the per-player editor were approved together with the grey locked previews and unlock chime. Use these drills after changes to the lobby, match results or LAN snapshots.

![Two simultaneous edits in Cat Select. P1 can equip Tabby while P2 previews the locked Live Wire outfit.](previews/wardrobe.png)

Run [Review Phase 6.command](../Review%20Phase%206.command) and open [the collection](http://127.0.0.1:8746/). Select a look for its [real unlock goal](design/phase6-plan.md#collection). Pause the loop and drag to inspect a frame. The dashboard and its shortcuts use disposable wardrobe profiles.

Select **Try lobby cards** or run [Try Lobby Cards.command](../Try%20Lobby%20Cards.command). Two temporary players start inside their cards. P1 has all items and starts on Tabby fur with the Night Market outfit. P2 previews a locked Live Wire with six minutes and 38 attacks. Switch P1’s fur while P2 browses outfits. Equip P1, then change P1’s cat while P2 keeps mixing. Check that the open card keeps its choices when a different player joins or leaves.

| Input | Open | Change category | Change item | Equip | Cancel |
| --- | --- | --- | --- | --- | --- |
| WASD | C | W / S | A / D | C | Q |
| Arrows | K | Up / Down | Left / Right | K | Slash |
| Pad | Click LS | Click LS for next or use up / down | Left / Right | A | B |
| Pointer | Wardrobe | Header arrows | Left or right half of portrait or item row | Equip | Back or right-click card |

Start on Outfit for a complete set. Mix parts without leaving the card. A locked item stays grey and shows progress. Switch category to return to the last owned choice. Voice plays a sample. Victory previews the pose. Use Profile to change local saves. Guest is temporary and each saved profile belongs to one seat at a time.

Press **Unlock chime** for the isolated sound. In the short match listen for one chime as the crown lifts after the replay. Lower the Menus level to zero and check that another unlock stays silent.

Choose **Try all looks** or **Play unlock match**, then join with Space or controller A. Close one preview before starting the other. Both use temporary profiles. For persistence drills use the normal launcher with a separate test profile.

1. **Track a friend.** Give four seats the same cat and outfit with different colours. Cross at centre, slide, reverse and fire near a crown pickup. At maximum zoom out, identify each seat before and after the crossing. Repeat with follow camera and CRT. Flag the first frame where a player, weapon or warning becomes unclear.
2. **Try before earning.** Join two local profiles and a temporary Guest. Preview a locked set, back out, then equip a starter. Check keyboard, pointer and controller. Remove the middle seat and confirm the remaining players keep their looks. Restart and check saved choices.
3. **Check the gates.** Play the unlock match. The temporary profile has already met the 50-attack goal and needs one tick of play to reach ten minutes. Finish against three bots, even with a loss. Check the Live Wire notice, return to the lobby and equip the set. In a regular game verify that a replay, abandoned match and lab drill leave progress unchanged. Each completed rematch should advance the counter once.
4. **Compare machines.** With three loopback guests, equip mixed sets, contend for one colour and start a match. Compare host and guest looks during play, highlights and podium under simulated loss. Disconnect one guest before completion. Only connected saved profiles receive credit, once each. Switch a guest from WASD to arrows before leaving. Confirm their equipped look returns to the original local seat. Rejoin and check for stale gear. Repeat on separate computers when available.

### Wardrobe regression checks

Run `./tests/run.sh all` for the headless, graphics and loopback suites. The wardrobe tests cover simultaneous keyboard input, pointer selection, simulated pads, both unlock gates, save recovery safeguards, replay appearance and seeded gameplay parity. The loopback test uses three guests. After generating the review assets, run `python3 -B tools/review/test_review.py --phase6` for the dashboard.

**Hands-on follow-up.** Try two physical pads at once, repeat the LAN drill on separate computers and play a fresh profile over several sessions to judge the 10–120 minute progression. In the regular game, only finished matches bank active round time and feats. A saved player can earn progress against bots and on a loss. Check that the reward stays available after restarting, with the old selection still equipped. Steam achievements remain future work.

### Playing across phases

Use the same protocol 23 build on every computer. Run `./Play\ Phase\ 5.command --lobby` from the integration checkout. Equip a mixed set and choose Midnight Express or Neon Concert. Try a bubble capture or a charged platform, then finish the match. Check the outfit during the effect, in the replay and on the podium. Return to the lobby and confirm that the equipped pieces stayed with the player. In Flood District, try a Bubble Gun capture below the waterline and throw Electric Tuna underwater. A bubble lifts the cat but the air meter keeps draining until the cat surfaces. The fish falls at 43% gravity. The regular launcher keeps its original weapon pool.

The wardrobe graphics test saves `phase6-flood.png` in the Godot user data folder. Check the air bar above the player tag and the three bubble escape dots below it.

The expansion replay test rotates all 18 starters and eight looks through the ten new layouts. It checks recorded surfaces, outfits, weapons, bubbles and breath against live play every quarter second. The snapshot test checks both players’ gear and looks across all 324 weapon pairings. The three-guest test combines mixed outfits with weapon effects, moving platforms, arena changes and a return to the original local seat. Run the review tests separately with `--phase5`, `--phase6` and `--phase7` after generating each dashboard’s assets.

## Phase 5 weapon tests

On the preview branch, start [Review Phase 5.command](../Review%20Phase%205.command) and open [the weapon dashboard](http://127.0.0.1:8745/). The first run needs Godot 4 and Python 3 with Pillow to make the GIFs. Use `./"Review Phase 5.command" --rebuild` to regenerate the latest batch after art or sound changes. Earlier batches rebuild only if media is missing. The server stores decisions by revision in `dist/phase5/feedback.json`, separately from Phase 4.

Choose **Playtest**, pick a mode and join with **Space**, **2** or controller **A**. Close the game window before launching another mode. The eight weapon drills use Claw Lab with seed 73 and automatically replace lost gear.

**Batch 7 · Final review**

- Open **Playtest → Ten arenas** or run `godot --path . --script tools/phase5_match.gd -- --tour`. The match has one bot of each level, ten rounds and overtime for a tie. Every weapon appears at least once. Look for the Rocket Launcher on Twin Peaks in round three and the Gravity Cannon on Orbit Nine in round eight.
- In **Play duel**, select Katana and Blaster. Bait a lunge, step back and shoot during recovery. Use **⇄** to swap sides. Next try Gravity against Scatter and check the six indicators as you catch and release a volley.
- Try **Tuna practice** and jump at the flash after the slap. Compare the warning with **Last cat grounded**. Does the struck player have a fair chance to escape?
- Under **Bot balance results**, compare Batch 6 with the final build. Each row counts wins by starting kit. Batch 5 retains its earlier comparison. In the lobby compare **Rules → Game set → Original** and **Expanded** on the same rotation. The host controls this choice.

**Batch 6 · Cat tricks**

The four trick drills repeat every 3.4 seconds. Try each with and without its switch in **G**. Click the row name to toggle, drag the bar to tune or use the D-pad and **A**. Look for **Perfect ms**, **Stomp ms**, **Flop ms** and **Crush width**. The regular launcher hides these rows.

| Playtest | What to try | What to watch |
| --- | --- | --- |
| Perfect catch | Tap **E** or pad **X** just before the thrown blaster reaches you. Return with keyboard **X** or pad **B**. | A late catch chimes and glitters gold. Try catching earlier for a normal throw. |
| Head stomp | Hold **W** or **A** to jump straight up. Let the partner step underneath, then hold **S** or D-pad Down. | Look for a rebound and short stun. Land normally to compare. |
| Playing dead | Hold **S + Z** or Down + **Y** before the shot. Release Meow once it passes. | The cat stays alive, slides if moving and briefly cannot attack as it springs up. |
| Lift practice | Wait on the Sunset Relay stripes once. On the next attempt step right at the alarm. | The approaching car only crushes grounded cats. Try calling a lift yourself in a match. |
| Magnet practice | Walk into range, leave when the tone starts, then approach again and stay close. | A broken link leaves three charges. A completed steal leaves two on the dropped Magnet. |

With Godot on your PATH, run `godot --path . --script tools/phase5_match.gd -- --catch`. Replace the final flag with `--stomp`, `--flop`, `--lift` or `--magnet` to change drills. Choose **Lobby** for local or network matches.

**Batch 5 · Matchups**

- Under **Playtest**, choose **You** and **Bot**, then **Play duel**. Start with Magnet against Gravity. Walk toward the charging cannon without pressing Fire. Try the reverse with **⇄**. Both kits reset after a KO. From a terminal use `godot --path . --script tools/phase5_match.gd -- --duel 14 15`.
- Try Bat against Tuna and knock the fish off the lit platform. In a group, free a trapped teammate with one Scatter shot, then try a separate follow-up shot. Compare the new **Bubble blop** with Batch 4 at the same volume.
- Expand **Bot balance results** to compare starting weapons [before and after tuning](design/weapon-interactions.md). Earlier batches keep their original clips. All playable drills use current rules.

**Batch 4 · Arena hazards**

- **Tuna practice** — Fire along the floor with **F** or **RT**. Hold **W** or controller **A** when the warning bar turns pink. The partner tries to jump on alternate charges. Stay grounded once to check the self-KO.
- **Bubble practice** — Shoot the partner and watch the three dots. Wait for the return shot and tap **W** or **A** three times to get out early. Hold the button instead to see the full lift. In a three-player game, fire a blaster through another cat’s bubble to free it.
- **Revisions** — Walk backward into range in Magnet practice. In Gravity practice the drill replaces the empty cannon. In **Three bots**, look for the single charge on top of Petal Pass in round two.
- Open combat tuning with **V**. Change **Shock ms** or **Float ms** and compare the warning and escape windows. [Track interactions](design/weapon-interactions.md) separately from clip approvals.

**Batch 3 · Stolen gear**

- **Magnet practice** — Stay close for 200 ms without firing to take the partner’s weapon. Fire it back with **F** or **RT** before the magnet returns after two seconds. On the next attempt, let the bomb enter the ring. Check that the fuse keeps ticking.
- **Gravity practice** — Hold **F** or **RT** just before the partner fires. Watch for the loose weapon and incoming shot near the muzzle. Release to send them back or hold through the automatic discharge. Adjust the reach of either new weapon with **V**.
- **Charged ball** — Compare a tap with holding **F** or **RT** for 0.7 seconds. **X** on keyboard or controller **B** also charges the throw. Release when the marker reaches the landing spot. Try holding aim up and releasing both controls together.

**Batch 2 · Escapes**

- **Rocket practice** — Fire horizontally, then try a second shot at the partner with the bat. Hold **W** or controller **A** to jump. Near the apex press **S + F** or **Down + RT**. Repeat close to the ground to see the self-KO risk.
- **Ball practice** — Use **F** or **RT**. Watch the violet brackets and countdown, then turn around and throw back toward the partner. Check that the marker moves when the bat hits the ball. During a match, recover the ball where you left it.
- Both partners try to bat every second shot within reach. Use **V** for missile speed and swap delay, **G** for recoil strength.

**Batch 1 · Return fire**

- **Blade practice** — Fire horizontally with **F** or **RT**. The partner jumps. Tap **E** or controller **X** just before the pink blade reaches you. Repeat without catching, then move out of its path.
- **Lid practice** — Face the shooter and listen for the block. Turn away for the next shot. Throw with **X** on keyboard or **B** on controller. Check that the shield disappears from your paws until you get it back.

**All batches**

- **Three bots** — Play first to three against Chill, Normal and Fierce. Try the changing pickups on Sunset Relay, Petal Pass and Neon Canyon. Press **V** to adjust blade speed, reach, turn time or lid speed.
- **Lobby** — Join friends locally or on LAN with this same branch on every device. The host can change the game set. Compare the marker and charge meter on both screens. Check who holds the stolen weapon and who gets credit after a redirected shot.

Pause any clip and use the frame slider to pinpoint a missed catch. Check **Sound FX** with headphones and compare the last round and empty trigger cues. Approve an item or request changes with a timing or mix note.

## Phase 4 checks

In [Batch 4](design/phase4-review.md), compare Heavy Lifting frames 7 and 8. Both eyes should move together and remain two pixels tall across the loop.

1. Choose **Playtest → Lobby**. Join with two pads and keys **1** and **2**. Change each cat and colour independently. Open the menu on one pad while the other seats edit their cards. Remove a middle player and check that each marker follows its device.
2. Check the bottom row in Cat Select. **W/S** should change the WASD player’s colour and **↑/↓** should change the arrow player’s colour. The card hints should disappear if the only player is steering the menu. Click the lower edge of Arena and check that the gap above it does nothing.
3. Try **LB/RB**, **[ / ]** and clicking the tab controls. Compare **B**, **Esc** and right click for back. Open the controller guide. Swap Jump and Grab, move Fire to a stick click and check that the old trigger shortcut disappears. Reset the pad, cancel a remap and adjust a mixer slider. Compare the guest view with the host.
4. Choose **Playtest → One round**. Watch the final hit on Petal Pass and skip the replay with Enter, a click or pad A. Check that the podium plays once, the scores stay fixed and **Replay** still works. Repeat with Final replay and Hit effects off in **Settings → Display**. Turn on Rumble with two pads and verify that only the affected seat vibrates.

Try the eight cat calls and check the Voices slider. Finish a match with four players to see all podium places. Compare a muted finish, a full fanfare and a quick rematch. Check that the normal track returns each time.

For the [Phase 4 review](design/phase4-review.md), play the five-round match against three bots. In Sky Market, Switchyard and Orbit Nine, compare music and ambience independently with **F4**. In Cinder Pit, check that only the shortest fuse ticks and accelerates before detonation. Verify that a close shot flattens the ears without interrupting movement. Pause, resume and return to the lobby to check the audio transitions.

## Replay and ammo checks

- Finish two rounds on different maps. On the podium choose Replay. A quick tap should leave the loop alone. Hold a direction for 0.45 seconds to step once, then release. Try both mouse targets, D-pad, shoulders and keyboard. Rematch and revisit the earlier game. Lobby clears the archive.
- Empty a Double. Listen for both shots and then the descending double click. Hold Fire through cooldown and check for silence, then press again for one dry click. Throw the empty Double, catch it and verify zero ammo. Grab a fresh pickup. Repeat with Weapons muted and on a guest.

## Phase 7 review

Run [Review Phase 7.command](../Review%20Phase%207.command) and open the [local dashboard](http://127.0.0.1:8747/). The first build uses Godot 4.7.2, Python 3 and FFmpeg. The launcher refreshes stale arena clips. Use `--rebuild` to force a new capture. The Dark Orbit clip covers a full nine-second pass. The other nine clips last six seconds each. On each variant, use **Show** to compare the original layout. Feedback and previous clips stay under `dist/phase7/`.

**Play the tour** starts the same match as [Play Phase 7.command](../Play%20Phase%207.command). Press Space or A to join three bots. Play ten rounds with the dynamic camera, starting with the revised train and concert and ending with Dark Orbit. Ties continue into overtime. Close the game window before launching another drill.

- **Practice** on Midnight Express starts closer to the centre on the left roof. Run to either end to check horizontal tracking. Stand still for one pass, then reset with F8. Run towards the approaching sign and press Down just before it reaches you. Try Down + Jump from the roof and wait on the running board for the return pass. Run past either bumper to check the rail knockout with toys on and off.
- **Practice** on Neon Concert starts beside the pink speaker. Walk right onto it, stop and watch the four bars. Ride up, then drop through on the descent. Mute Music with F4 and repeat. On the bottom floor watch for the DJ raising both paws. Leave the two vents before the burst. Switch to Dynamic in the pause menu and check the same cues.

## Arena picker

Open **Arena** from Cat Select. Switch tabs with **LB / RB**, **[ / ]** or a click. Highlight a row with up/down or the pointer. Scroll the ten-row window with the wheel or the arrows above the list. The range includes the shuffle row in match selection. The preview shows the arena at the start of the round, with light platform edges and gold moving ledges. **Arena toys** changes the preview too. Previewing a map leaves the rotation unchanged.

1. Press **A / Enter** or click Petal Pass, Switchyard and Orbit Nine. The numbers show the play order. Remove Switchyard and add it again to move it to the end.
2. Press **B / Esc** or click **Done**. Start a match and play four rounds. Expect Petal Pass, Orbit Nine, Switchyard, then Petal Pass again. Rematches restart the list at the first pick. Network guests can review the host’s list.
3. Keep one map selected to repeat it. Choose **All arenas** or remove the last pick to shuffle all twenty maps without repeats until the bag is empty.

Solo Map Lab opens on the first pick or a random map under **All arenas**. The pause menu changes the lab map directly and leaves the match rotation intact.

![Three numbered picks and the Petal Pass preview](previews/arena-picker.png)

## Map Lab

Launch [Play Map Lab.command](../Play%20Map%20Lab.command) on macOS and choose a keyboard or pad. In the regular game, join alone, leave bots out, choose **Arena** and press **Start / Space**. **F6 / F7** cycle maps, **F8** restores everything and **F9** changes weapon. **Start / Esc** opens the same controls and the camera selector.

Turn **Rules → Arena toys** off to compare fixed routes without props, hazards or special traversal. The switch is shared with the host's **Settings → Party** page. Claw Lab stays a separate movement course.

| Arena | What to try | How to counter it |
| --- | --- | --- |
| Sunset Relay | Stand on the glowing lift arrows by the outer doors. A car rises from street level, pauses at each hallway and carries you onto the roof. | Jump out early or drop through. The car retracts empty. In the Phase 5 preview its descent can crush a cat standing on the stripes. The spring still works. |
| Split Summit | Ride the centre cable car across the gap. Its drone and dispenser move with it. | Wait for the return trip or use the lower portals. |
| High Voltage | Jump from the marked fan grates for 34% more takeoff speed. | Break the cell on the same ledge. The fan stops and its arrows go dark. |
| Switchyard | Ride the freight shuttle. Hit the red bolt on either upper corner container with a weapon, dash or explosion. | Jump to another route before the deck drops. |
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

Flood grates follow the tide. Other broken sections lose collision immediately and return after four simulation seconds. Dotted lights show where the floor will return. The associated dispenser disappears with the floor. Restored sections can be broken again.

[See all twenty arenas](previews/arenas.png) in rotation order. For a direct start use `godot --path . -- --map-lab`.

## Bot drills

- Set a Blaster starting kit and fire along a long platform. Try one shot, a follow-up and a shot above the cat. Chill reacts later and needs more time between dodges. Normal and Fierce can slide when running with room to stop. Fierce can also return shots with a bat. Try a ricochet that comes back at its owner.
- Loop Split Summit, Switchyard and Orbit Nine with respawns enabled. Lure a bot across a gap, then break a platform or wait for the shuttle to move. Watch for braking, steering toward a surviving ledge and a recovery dash if one remains. Repeat with dash disabled. A knockback or a collapsing floor can still send a bot over the edge.

## Quick multiplayer pass

1. Join with a pad and press **Y**. Set **Add bot** to Chill, confirm, then repeat with Normal and Fierce. Change a bot by highlighting its row and pressing left/right. Try removing the middle bot. The others should keep their levels. Chill picks up its starter and holds the ledge for roughly 2–3 seconds. Try approaching it on a long platform with room to back away. Normal pursues right away. Against Fierce, try firing a level shot into a bat, throwing a weapon or leaving a bomb at its feet. Watch for returns, catches and jumps. With a ranged weapon it can step back between attacks.
2. Use **LB / RB** to move from Bots to Arena, Rules, Settings and Network. Confirm the other pad can still edit its own card after you return. In **Settings → Button mapping**, assign an occupied button and verify the swapped action in **Controller guide**.
3. Pick Split Summit or Switchyard and race for the crown on the moving platform. Each arena has four spawn pickups and one to four additional stations. Ordinary pickups return after **8** simulation seconds, crowned pickups after **12**, vending stock after **10**. Drops keep their remaining ammo. Claw Lab keeps its full rack and **4** second refill.
4. Check the themed pools on Petal Pass (Bow and Katana), Cinder Pit (Bomb and Sticky) and Orbit Nine (Ricochet and Grapple). One Shot clears floor gear. Sword Night replaces the normal rotation with blades.
5. Set **First to 1**. Win twice with one cat, then once with another. The podium should show three matches, a streak of one for the new champion and two wins for the first cat. Return to the lobby and start a fresh series.
6. Repeat with a [network guest](network.md). Compare the host and guest scores, missing platforms and moving gear. The final replay is recorded locally.

![Choose a difficulty for the next bot or adjust a seated bot](previews/bots.png)

## Debug text

Open **Tuning → Debug text** or **Settings → Display → Debug text**. These local switches start off. Toggle any combination and close the menu to inspect the match.

| Switch | What to check |
| --- | --- |
| Frame rate | Rendered FPS and configured physics rate. The game simulates at 120 Hz. |
| Network stats | Connection role and round-trip time in ms. Hosts see the highest guest ping, guest count and peak compressed packet size. Guests see incoming bytes per second and gaps. |
| Simulation | Elapsed round time, zoom percentage, active shots and sparks. |
| Inputs | Per-seat action bits in order of left, right, up, down, jump, grab, fire, dash, throw and meow. A dot means released. |

Press controller **Back** to open tuning, then use **LB / RB** to cycle Tuning, Combat, Movement and Camera. Up/down selects a row, left/right adjusts it and **A** activates a button or toggles a feature in the movement and combat panels. **B** closes the panel. Pause first to freeze play.

## Claw Lab

Start with **A / Start** on a pad, **1 / Space** for WASD or **2** for arrows. For solo practice press **T** or controller **X** immediately. For more fighters, join additional inputs, add bots or invite guests. Eliminated cats return on the next 120 Hz tick. The score stays at zero. Pause and select **Lobby** to leave.

| Drill | What to try |
| --- | --- |
| Dash gap | Jump from an upper ledge, then use R, the physical key immediately right of L on a US keyboard, or LB. You get one horizontal burst until you land. The DASH label dims while spent. Bullets can still hit you. |
| Wall route | Hold toward either striped boundary as you fall. Grip slows the descent briefly. Jump against the wall to launch away. A wall jump keeps the current dash charge. |
| Slide jump | Run along the base and tap down to slide under level shots. Jump during the slide and keep steering forward to carry speed. From a normal stance, down and jump together still drop through a ledge. |
| Fast fall | Hold down as you reach the top of a jump to dive to the next ledge. |
| Recoil | Pick up Scatter or select it with Kit. Jump and fire away from your destination. Blaster and Bow have lighter kicks. Bomb throws have none. |

### Movement editor

Open **G** or **Tab → Move**. Click a name to toggle its feature. Related speed and duration rows share their switch. Drag a bar or scroll for fine steps. **Reset** restores all movement defaults, **Train** restarts Claw Lab and **<>** moves the editor to the other side. The editor stays live during play. Pause first to adjust without action continuing.

On a controller, press **Back → Y**, select rows with up/down, adjust with left/right, toggle with **A** and close with **B**. Only the controller operating the editor is reserved. Other local players, bots and guests can keep moving. Button prompts follow the latest input.

Speeds use simulation units per second and durations use milliseconds. **Carry** reduces air braking above run speed while steering forward. **Recoil** scales gun kick. **Echoes**, **Dust** and **Squash** control dash silhouettes, landing particles and the landing pose. Use the main tuning page for run speed, jump, gravity, air acceleration, coyote time and input buffering. Changes last for the session.

## Combat

Open Claw Lab with **T**. Press **V** or controller **Back → RB** to open Combat. Click a feature name to toggle it, drag or scroll its bar, or use the D-pad and **A**. Click the kit name or press **K** or controller **Y** to cycle the starting weapon. This restarts the current round with the same kit for every seat. From the lobby it sets the next starting kit. **Reset** restores combat tuning. Use **G** for recoil strength and **Tab** for shot speed, standard bomb fuse and blast radius.

| Weapon | Try this |
| --- | --- |
| Double | Fire twice in quick succession. Jump and aim backwards to cross the central gap. Double % changes spread. |
| Ricochet | Shoot at a side wall, then slide to dodge the return. After its first bounce a round can hit its shooter. The default limit is three bounces. |
| Katana | Face the shooter and slash just before a bullet reaches you. The forward arc slices bullets and arrows. Aim up for a rising lunge. |
| Bat | Swing into an incoming shot, thrown weapon or grenade to return it. Knock a rival into the side wall within 450 ms for an elimination. |
| Sticky | Fire at a cat, wall, platform or pickup. A trapped pickup transfers the grenade to the cat grabbing it. Watch the flash speed up as the fuse runs down. |
| Grapple | Hold fire toward a wall or aim up at a ledge to reel in. Release to detach. Aim at a distant pickup to bring it to your feet, then grab it. The hook uses the weapon slot. |

**Throw** with X, apostrophe or controller B to send your loaded weapon spinning. A direct hit knocks out a cat. Retrieve it with its remaining ammo. Fire with a bomb to light its fuse. Throwing the weapon passes the unlit pickup instead.

**Grab** with E, comma or controller X just before a thrown weapon arrives. The default catch window is 125 ms. Grab beside an armed rival to steal their weapon. A 420 ms cooldown prevents an immediate steal back. Catching has priority over nearby loot.

**Feedback** includes coloured sparks on contact, bouncing shell casings, sparks pushed by blasts, blinking fuses and floating knockout ghosts. Sparks % adjusts the burst count. In competitive rounds the final elimination locks the score and the host advances the scene at 25% speed for 450 ms by default. Slow ms adjusts the duration and Time % the speed. Training skips the finish.

## Match controls

- **F1**, **Tab** or controller Back opens the tuning menu. Play continues while it is open. Use the mouse to adjust sliders and the ↔ button to move the panel. Settings last for the session.
- Try **Respawn** for continuous practice. **Kit** cycles the starting weapon. Both restart the round. Use **Restart** to reset the current arena. Use **Next** to test each layout.
- Use **Hitboxes** to check damage areas and pickup range. Turn on **Debug text → Inputs** to check actions.
- With **Ghost cats** on, fly after a knockout. Grab toggles spectating, Jump changes the followed player and Fire sends a heart. Enable **Ghost nudges** to bump loose gear with the emote. If simultaneous keyboard inputs disappear, try controllers to avoid keyboard rollover limits.
- **Esc** closes the menu or pauses. **Start** toggles pause during play. **L** returns to the lobby while paused, tuning or after a match. **F4** opens the audio mixer. Use arrows to adjust levels or **Enter** to skip tracks. **M** toggles sound. **F11** toggles fullscreen.

## Camera and larger arenas

Press **F3** to open or close the camera panel. The host and local players can also select **Tab → Camera**. Use the mouse to drag sliders or scroll over them. Settings last until you quit. **Reset** restores the dynamic defaults. Guests can tune their own view with F3 without changing the host's settings.

**Dynamic** follows the living fighters, pulling back faster than it zooms in. **Fixed** centers the entire arena. Seventeen layouts fill the screen at 100%. Sky Market and Midnight Express fit at 67%, and Neon Canyon at 50%. HUD text, player tags and menus stay the same size. Use **Medium** or **Large** to start that stage immediately with the current roster or reset the current round there. Only the host or local game can change maps. To explore alone, enter Map Lab and use the pause menu to switch cameras.

| Arena | Size in art pixels | Layout |
| --- | --- | --- |
| Midnight Express | 480 × 270 | Full locomotive, tail and lethal rails at both ends |
| Sky Market | 480 × 270 | Suspended stalls, central high route and continuous street |
| Neon Canyon | 640 × 360 | Two towers, a suspended bridge and a gap in the lower floor |

**Max zoom** limits the close view. The camera favors whole display pixels at stable levels, so a small adjustment may keep the same level. **Margin** leaves room around players. **Dead zone** ignores small position changes. Higher **Pan speed** and **Zoom speed** respond faster. **Jump lead** adds upward framing during ascent. Set **Parallax** to 0 to lock the skyline. The camera can widen immediately to keep a respawning or fast-moving cat in view.

## Pixel rendering

The HUD, controls and lobby use a 320 × 180 grid. The default 1280 × 720 window displays each UI pixel as a 4 × 4 block. The arena is drawn on a single native pixel grid before zooming. During fractional zoom, only display pixels crossing a sprite pixel boundary blend adjacent colors. The camera locks the origin to whole display pixels at settled integer scales. Godot uses integer scaling and centers the picture with borders when the window is between sizes. Try 960 × 540, 1280 × 720 or 1920 × 1080 for an exact fit.

Movement and collision use four simulation units per art pixel and each arena supplies its own bounds. Each rendered frame interpolates the last two physics samples for players and shots, then rounds once to the nearest art pixel. Animation follows distance travelled. The tuning sliders also accept mouse wheel steps for fine adjustments.

## CRT display

Press **C** to toggle the CRT shader. It starts off. It adds glass curvature, scanlines, an RGB mask, softened highlights and darker rounded edges. At smaller window sizes the mask and scanlines fade to reduce interference. The effect runs after the camera scales the arena.

[Back to the README](../README.md)
