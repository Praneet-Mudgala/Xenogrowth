# XENOGROWTH
## A turn-based alien survival roguelike

<img width="1277" height="711" alt="image" src="https://github.com/user-attachments/assets/df162f85-d09c-4899-b437-4ee1004798e7" />

Made for Hack Club Terra Week 7, with the theme "Gather".
Built in Godot 4.7.2

## About the game

Xenogrowth is a turn-based survival roguelike where you play as a small organism trying to survive in a dangerous alien ecosystem filled with hostile creatures and exotic plants. You can explore a procedurally generated world and fight enemies to collect biomass, which can help you heal and evolve to survive. Xenogrowth follows the theme "gather" because your goal is to collect biomass to evolve your organism and heal it to survive. 

## Gameplay

Xenogrowth is turn-based, so you make one action at a time. You start with 5 health, 0 biomass, a basic stringshot attack, and two actions per turn. You have four choices for each action:

### Movement

You can move in 8 directions around you by spending one action
WASD to turn and ENTER to select
ESC to cancel

### Attacking

You can attack in 8 directions around you by spending one action
WASD to turn and ENTER to select
ESC to cancel

### Healing

You can heal one heart by spending one action and 10 biomass

## Mutating

You can mutate by spending one action and 25 (increases over time) biomass
This has not been added to the game, unfortunately...

## Enemies

Currently, there is one enemy type. An unknown creature similar to a spider that has two actions per turn, 2 health, 1 damage, and the ability to heal
It's AI currently follows a checklist of importance.
If the player is in range, it attacks
If it is damaged it heals
If not then it moves to the player

Plan out your moves or these creatures could punish you!

## World Generation

Currently, the world only generates vertically forever. There are three rooms that are picked 
randomly and created.

## How to play

Press this link to play in your browser: https://praneet-mudgala.github.io/Xenogrowth/
Enjoy!

### Accessing the source code

If you want to access the source code or run the game locally:
1. Clone or download this repository
2. Import the project.godot file into Godot 4.7.2
Enjoy!

# For reviewers:
Currently, the game just continues infinitely with the same enemies. I didn't have time to add any of the fun mechanics...
Controls:
Mouse to select one of the buttons
WASD to turn in move/attack mode
ENTER to confirm a choice
ESC to exit move/attack mode
