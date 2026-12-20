# Fuse Cats development roadmap

[Playable features and backlog](../roadmap.md) · [Detailed design ideas](ideas.md) · [Playtesting](../playtesting.md)

Aim for a first round someone can understand in ten seconds, a movement system worth mastering and eliminations that make the losing player laugh. Keep the 320 × 180 art grid, shared screen, identical competitive hitboxes and immediate access to the full competitive kit. Cosmetics can carry progression. A new mechanic needs a readable tell, a response and a way to test it alone.

## Starting point

Phases 1–3 delivered movement and practice tools, weapons and effects, party rules and controller settings. The current game adds ten remastered arenas, bots, an ordered rotation, LAN play, rematches and a podium. Keep the [feature inventory](../roadmap.md) as the record of what is playable. The ranges below are design targets.

## Milestones

| Phase | Intended experience | Work and completion check |
| --- | --- | --- |
| 4 · Feel and sound | Know what happened with a glance or a sound | New music, distinct effects, expressive cat poses, stronger impacts and finishes. Review clips, then test in a real match with four cats, CRT and audio toggles. Keep input timing and networking stable. |
| 5 · Weapon playground | Improvise a ridiculous escape or reversal | Prototype 8–10 new weapons in small batches. Try playing dead, perfect catches, stomps and environmental kills after the presentation pass. Every prototype should have a counter and a bot drill. |
| 6 · Wardrobe | Recognise a friend instantly | Layer fur, outfits, faces, tails, voices and celebrations. Save local profiles and unlock cosmetics. Verify four similar cats remain distinct at maximum zoom out. |
| 7 · World expansion | Read a new arena through one landmark and one rule | Add 6–8 locations first, then variants toward 20–24 locations. Check every spawn, traversal with disabled assists, preview and host snapshot. |
| 8 · Party | Build a memorable evening from a short ruleset | New modes, modifier cards, teams, saved presets, favourite rotations and weapon pools. Check ties, team scoring and host control. |
| 9 · Solo challenges | Retry a skill room instantly and see improvement | Author a small reusable room format, medals, time trials, ghosts, survival and daily seeds. Prove a short course before producing 50–100 rooms. |
| 10 · Arcade | Finish a 20–30 minute run with a story to tell | Rival encounters, mini-bosses, a rooftop finale and optional co-op. Verify every encounter with the starter kit. |
| 11 · Release | Join quickly and recover gracefully | Online play, reconnects, accessibility, performance and signed builds where available. Test fresh installs on macOS, Windows and Linux with physical pads and separate hosts. |

## Phase 4 review cycle

The [Phase 4 review](phase4-review.md) is playable on `codex/phase-4-studio`. Players approved all seven animations, three songs and sixteen sound cues in the first review. No revision notes were recorded.

**Final pass ready for review.** Batch 4 shows Nori’s corrected regrip, the final impact and the skippable replay. The post-round hold, camera kick and opt-in rumble leave simulation timing unchanged. Twelve menu captures cover the shared lobby, guest view, match setup, settings, joining and pause. Each human seat now shows its selection.

**Third pass reviewed.** Ten approvals cover four podium reactions in one clip, the victory cue and eight individual cat voices. The remaining request was to shift Nori’s left eye one pixel with the right eye after regripping.

**Second pass reviewed.** Batch 2 adds three cat reactions, two scores, three ambient loops, a flyby, two fuse warnings and three menu cues. The isolated five-round match pairs each map with its score. Use seven mixer sliders to test a busy fight. Thirteen items were approved. The eye animation was the only revision request.

1. **First playable pass.** Expand the shuffle with original chiptunes, give weapons distinct voices, animate cat reactions and make contact easier to read. Produce GIFs from the actual renderer, full songs and isolated effect samples. Supply a quick local match for context.
2. **Player review.** Start each asset pending. Record approvals and specific revisions separately. Listen at normal mix levels during a busy fight. Check tiny silhouettes both close up and across the arena. Re-review changed versions.
3. **Final checks.** Compare automatic and manual replays, try skipping to the podium and verify each lobby cursor across devices. Keep the three universal trick prototypes separate from the presentation review.
4. **Before merging.** Resolve review notes, repeat gameplay, graphics and LAN checks and compare physical controllers and speakers. Approval of an asset records a preference, it does not merge a branch.
