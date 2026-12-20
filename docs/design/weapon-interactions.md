# Phase 5 weapon interaction checklist

Use this before promoting preview weapons. A clip approval covers that clip alone. With ten original weapons and eight prototypes there are 153 different pairs plus 18 same-weapon matches. Swap seats and repeat when order, aim or ownership can change the result.

## Cases already exercised

| Setup | Observed outcome | Repeatable check |
| --- | --- | --- |
| Magnet against a blaster, bat, bow or tuna | A nearby blaster transfers with its ammo even behind the shooter. The other three stay put. | `tests/stolen_gear_tests.gd` |
| Magnet with bombs and stickies in range | Free bombs come first, attached stickies stay attached and thrown gear retains ammo. | `tests/stolen_gear_tests.gd` |
| Gravity against blaster fire and a loose gun | Release transfers captured fire and throws the gun once. Cancellation preserves the original shooter. | `tests/stolen_gear_tests.gd` |
| Bubble against a lid or a third cat’s blaster | The lid blocks a frontal hit. A blaster pops the occupied shell without killing the cat. | `tests/arena_hazards_tests.gd` |
| Tuna on a linked deck | Grounded cats on the linked deck take the shock. Jumping, broken sections and wood interrupt contact. | `tests/arena_hazards_tests.gd` |

## Next pass

- [ ] **Redirects** — Bat and katana against each projectile in flight and after it lands. Check both legs of a returning blade, a redirected rocket, a linked ball, an armed tuna and a bubble.
- [ ] **Ownership** — Magnet, grapple, grab and catch on the same tick. Include an empty gun, a charged weapon, a thrown bomb and gear carrying a sticky. Count ammo, live projectiles and drops after each transfer.
- [ ] **Gravity** — Compare every projectile inside, outside and behind the field. Try two cannons, a full field, disarm during charge, a trapped wielder and a KO on release.
- [ ] **Bubble** — Test rescues versus scatter pellets, ricochet, explosives, returning blades and melee. Repeat with a second bubble, a pending teleport, a ceiling and a pit below.
- [ ] **Tuna** — Hit a moving lift, a collapsing bridge and a shared circuit twice. Compare shock timing against a dash, a bubble, a teleport and the thrower dying.
- [ ] **Round boundaries** — Try simultaneous KOs, disabled weapons, respawn, rematch, replay and disconnect. Verify the same winner, gear and hazard state on the host and three clients.

For each failure record both weapons, arena, seed, seat order, inputs and tick, expected outcome, actual owner and ammo, and a replay or screenshot. Start in Claw Lab with seed 73. Repeat timing-sensitive cases in the arena where they occurred and on separate machines with delay. Add a regression test when a ruling is settled.
