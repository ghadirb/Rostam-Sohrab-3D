# Rostam & Sohrab — Game Design Brief

## Product direction
An original third-person action-adventure for Android, inspired by the emotional world of the Shahnameh. The tone is mythic, grounded and human: courage has a cost, and the truth behind a conflict matters more than simply defeating an enemy.

## Narrative premise
The first chapter, **The Wolfstone Pass**, begins with Rostam reaching a mountain pass after a caravan messenger disappears. Raiders have occupied the old stone gate. After the fight, a golden marker leads to a token in the camp; its engraving reveals the name Sohrab. The next chapter follows the trail rather than rushing the central tragedy.

This is an original adaptation, not a scene-by-scene reproduction of any modern film, game or translation.

## Chapter 1 playable loop
1. Reach the old gate and survive three raiders.
2. Use melee attacks, jump and timed dodge windows.
3. Raiders approach and attack at close range. Their weapon glows red briefly before each strike, signalling a dodge opportunity.
4. Rostam has 100 health. When it reaches zero, he respawns at the pass entrance with full health.
5. Defeat all three raiders to reveal the golden camp marker.
6. Approach the marker and press E, or tap Examine on mobile, to reveal the engraved token and complete the chapter.
7. Chapter completion is stored in user://progress.cfg; on a later launch the game acknowledges the saved completion while allowing the chapter to be replayed.
8. After completion, press R or tap the on-screen Replay button to restart the chapter.

## Controls
- Move: WASD / on-screen directional pad.
- Camera: right mouse drag / touch drag on the right half of the screen.
- Attack: F / Attack button.
- Jump: Space / Jump button.
- Dodge: Shift / Dodge button. Dodge briefly grants invulnerability; use it when an enemy blade flashes red.
- Interact: E / Examine button (available after clearing the raiders).

## Visual direction
- Visual pillars: ancient Iranian highland atmosphere; warm late-afternoon light; restrained, tactile materials.
- Composition: a stone gate frames the route, distant campfire draws the eye, rock ridges form a natural arena.
- Performance: procedural low-cost meshes for the first prototype; replace with optimized licensed or original assets after gameplay is validated.
- Character blockout now has procedural limb motion for locomotion and a weapon-swing animation. The campfire light and flame use subtle time-based motion. Raider weapons use a brief red emissive telegraph before attacks.

## Acceptance criteria
- Third-person camera follows the player and rotates by mouse or touch drag.
- Player can move, jump, dodge and attack.
- Three enemies approach, telegraph their attacks, attack at close range, and can be defeated.
- Player health is visible and defeat triggers a respawn.
- Objective counter updates and chapter completion requires examining the camp clue.
- Touch controls include a contextual Examine button; keyboard remains available.
- Chapter completion persists across launches.
- Project opens with Godot 4.4+ using Compatibility renderer.

## Roadmap
- Replace blockout characters with original rigged Rostam and raider models.
- Replace procedural motion with authored animation clips and polished combat animation.
- Add authored terrain, ruins, vegetation, particles, ambient audio, music and Persian voice acting.
- Add chapter transition and richer checkpoint/save slots.
- Profile and tune on real Android devices; create signed Android export presets and APK/AAB only after device testing.

## Prototype limitations
Current character meshes remain blockout proxies, not final realistic character models. Procedural motion is not a substitute for skeletal animation. There is no voice acting, finished soundtrack, multi-chapter progression, or final Android export yet. The first chapter's combat, clue interaction and simple completion persistence are implemented in source, but balancing and touch-device testing remain necessary.
