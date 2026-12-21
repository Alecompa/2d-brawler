# Fuse Cats development roadmap

[Playable features and backlog](../roadmap.md) · [Detailed design ideas](ideas.md) · [Playtesting](../playtesting.md)

Aim for a first round someone can understand in ten seconds, a movement system worth mastering and eliminations that make the losing player laugh. Keep the 320 × 180 art grid, shared screen, identical competitive hitboxes and immediate access to the full competitive kit. Cosmetics can carry progression. A new mechanic needs a readable tell, a response and a way to test it alone.

## Starting point

Phases 1–4 delivered movement and practice tools, weapons and effects, party rules, controller settings, music, character reactions and match replays. The current game adds sixteen distinct arenas and four variants, bots, an ordered rotation, LAN play, rematches and a podium. Keep the [feature inventory](../roadmap.md) as the record of what is playable. The ranges below are design targets.

## Milestones

| Phase | Intended experience | Work and completion check |
| --- | --- | --- |
| 4 · Feel and sound · Complete | Know what happened with a glance or a sound | Seven songs, a victory theme, eight cat voices, reactive animation, controller feedback, a live button guide and skippable replays. All 64 review items approved. |
| [5 · Weapon playground](phase5-plan.md) · Integrated | Improvise a ridiculous escape or reversal | Prototype 8–10 new weapons in small batches. Try playing dead, perfect catches, stomps and environmental kills after the presentation pass. Every prototype should have a counter and a bot drill. |
| [6 · Wardrobe](phase6-plan.md) · Complete | Recognise a friend instantly | Eight approved outfits, four saved profiles and Guest. Players mix pieces, voices and celebrations independently in [their lobby cards](../playtesting.md#phase-6-wardrobe-drills). Six sets unlock through match time and feats. |
| [7 · World expansion](phase7-plan.md) · Complete | Read a new arena through one landmark and one rule | Six locations and four variants bring the rotation to twenty layouts. Both review rounds are complete. |
| 8 · Party | Build a memorable evening from a short ruleset | New modes, modifier cards, teams, saved presets, favourite rotations and weapon pools. Check ties, team scoring and host control. |
| 9 · Solo challenges | Retry a skill room instantly and see improvement | Author a small reusable room format, medals, time trials, ghosts, survival and daily seeds. Prove a short course before producing 50–100 rooms. |
| 10 · Arcade | Finish a 20–30 minute run with a story to tell | Rival encounters, mini-bosses, a rooftop finale and optional co-op. Verify every encounter with the starter kit. |
| 11 · Release | Join quickly and recover gracefully | Online play, reconnects, accessibility, performance and signed builds where available. Test fresh installs on macOS, Windows and Linux with physical pads and separate hosts. |

## Phase 4 review cycle

The [review guide](phase4-review.md) covers the four batches and three playtest shortcuts. The local dashboard keeps feedback with each version. The first four reviews covered 64 distinct items.

| Batch | Delivered | Feedback |
| --- | --- | --- |
| 1 | Seven animation and contact clips, three songs and sixteen sound cues | All 26 approved |
| 2 | Three reactions, two scores, three ambient loops, flybys, fuse warnings and three menu cues | 13 approved. Keep both eye rows clear of the weapon |
| 3 | Revised regrip, four podium performances, a victory theme and eight voices | 10 approved. Move the left eye with the right after the regrip |
| 4 | Corrected regrip, knockout and replay clips, twelve UI screenshots | 13 approved. Lower the lobby rows, explain colour selection and compare two controller diagrams |

**Final revisions approved.** The action and match rows moved down five art pixels. The footer shows separate cat and colour controls for the players editing their cards. Controller A, the cat gamepad with live binding lists, was selected after comparing two layouts. The revised local lobby, guest view and controller guide were approved. All 64 current versions passed review.

**Verification.** Automated coverage includes gameplay, bots, input, menus, replay framing, audio, CRT, native rendering and a host with three loopback guests. Check the mix on real speakers, rumble on physical controllers and host and guest timing across separate machines in the next group playtest.

## Next milestone

The [Phase 5 plan](phase5-plan.md) groups eight weapon candidates into four reviews and reserves a separate pass for universal tricks. All 22 previews from the first two batches were approved. Batch 3 received eight approvals and three revision requests. Batch 4 received ten approvals and four revision requests. Batch 5 applies those changes and adds a playable duel for every pair of the 18 weapons. Batch 5 received eight approvals and one revision request. Batch 6 adds the Magnet wind-up and four independently tunable tricks with drills. All 18 Batch 6 items were approved. Batch 7 has five new examples and a ten-arena tour. Check the [final matchup results](weapon-interactions.md#final-balance-pass) against human play before merging.
