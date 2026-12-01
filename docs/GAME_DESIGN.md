# Rostam & Sohrab — Game Design Brief

## Product direction
An original third-person action-adventure for Android, inspired by the emotional world of the Shahnameh. The tone is mythic, grounded and human: courage has a cost, and the truth behind a conflict matters more than simply defeating an enemy.

## Narrative premise
The first chapter, **The Wolfstone Pass**, begins years before the central confrontation. Rostam reaches a mountain pass after a caravan messenger disappears. Raiders have occupied the old stone gate. Clues at their camp point toward a young warrior whose name is not yet revealed. The story will build toward the tragic recognition between Rostam and Sohrab without rushing the reveal.

This is an original adaptation, not a scene-by-scene reproduction of any modern film, game or translation.

## Core loop
Explore a readable area, follow environmental clues, engage enemies with timed melee attacks and evasive movement, then unlock the next story beat. Combat creates risk; exploration and recovered clues provide context and motivation.

## Vertical slice acceptance criteria
- Third-person camera follows the player and can rotate by mouse or touch drag.
- Player can move, jump, dodge and attack.
- Three enemies approach the player and can be defeated.
- The objective counter updates and the first chapter reaches a completion state.
- Touch controls are visible on mobile; keyboard controls remain available for desktop testing.
- The scene runs with Godot 4.4+ using the Compatibility renderer.

## Art direction
- Visual pillars: ancient Iranian highland atmosphere; warm late-afternoon light; restrained, tactile materials.
- Composition: a stone gate frames the route, distant campfire draws the eye, rock ridges form a natural arena.
- Performance: procedural low-cost meshes for the first prototype; replace with optimized licensed or original assets after gameplay is validated.

## Current prototype limitations
Character meshes are blockout proxies, not final realistic character models. There is no authored skeletal animation, voice acting, finished soundtrack, save system, damage model, or final Android export yet. These are explicit production tasks, not features claimed complete.
