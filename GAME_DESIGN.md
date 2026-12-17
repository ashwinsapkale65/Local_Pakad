# Catch the Thane local

Arjun, Meera, Sahil and Dev have the same abilities. The goal is to catch the fictional 09:15 local from Kopar Khairane. The player can take a shortcut, collect 40 coins or aim for a perfect journey. Every game uses the same 464 m route.

## Reading the route

| Distance | Decision |
| --- | --- |
| 0–310 m | Follow the gaps in the residential area, shops and market. The runner waits automatically if either crossing is closed. |
| 310–340 m | Check the current platform. If the pass is missing, stay on the left ticket pad for 0.72 seconds. Follow the gap in the ticket line. |
| 340–393 m | Choose PF 1 on the left or PF 2 on the right at both staircases. If stopped on the wrong side, steer across the landing. |
| 393–446 m | Avoid benches, bags and queues within the platform boundary. Watch the local arrive. |
| 446–464 m | Approach the green marker on the signed side. The runner boards automatically after the train stops, the doors open and passengers alight. |

Stairs lock lateral input between landings. No control leads onto a track. The clock keeps counting down at a gate. A timeout ends the journey even if the player has reached the platform.

## Movement

Swipe sideways for one lane, up to jump over low obstacles or down to slide under an overhead banner. Down in the air brings the commuter back to the ground. A collision costs 1.43 extra seconds and 17 stamina. The runner stumbles for about 0.77 seconds and steers toward a clear lane.

Sprint uses 24 of 100 stamina per second. Recovery restores 10 per second. Exhaustion blocks sprint until stamina reaches 25. Light rain slows the street pace by 5%, heavy rain by 10%. The umbrella removes this penalty.

| Pickup | Effect | Cooldown in game seconds |
| --- | --- | --- |
| Cutting Chai | Immediately refill stamina | 2 |
| Vada Pav | Halve sprint drain and gain about 3 m/s for 4 seconds | 6 |
| Auto Ride | Travel about 26 m in a street section | 8 |
| Focus Mode | Slow the game clock and movement to 55% for 4.6 real seconds | 6.5 |
| Time Bonus | Add 5 seconds immediately | 2 |
| Smart Commuter | Show green arrows toward the clear lane for 8 seconds | 9 |
| Umbrella | Keep dry-weather pace for 16 seconds | 17 |

Different powers can overlap. A pickup of the same type during cooldown has no effect. Chai and Time Bonus show short feedback timers. Their awards apply once.

## Modes and difficulty

Office Rush draws from all weather conditions. Rush Hour Challenge uses the heavy crowd and allows an additional event. Monsoon Challenge requires light or heavy rain. Each mode keeps a best score and selected difficulty. The four ranks start at 68, 60, 58 and 55 seconds before random and situational allowances. Recent outcomes can shift the rank by one, and Rush Hour adds a rank for non-beginners. The effective rank stays within the four levels. Lower ranks can get a 7% pace boost near a tight finish.

## How the score works

Distance pays 10 points per metre. A clear row earns 40 points and a coin earns 50, both times the current multiplier. Every four consecutive clears raises the multiplier by one up to 4×. A hit breaks the chain. Auto Ride skips rows without earning clears. Each correct stair gate earns 100. Waiting at traffic signals and passing moving vehicles earn no bonus.

Boarding awards 500 plus 100 per remaining second, three per remaining stamina point and three per route percentage point. At least 95% accuracy with no wrong turn adds 550. Collecting at least 40 coins and boarding adds 300. Accuracy counts cleared rows among evaluated rows. Route efficiency starts at 100 and deducts 12 per wrong turn, three per hit and one per lane change beyond the allowance of 1.7 times the row count.

A miss earns Late Latif. Successful journeys progress from Regular Commuter to Smart Mumbaikar at 75% accuracy and Local Expert at 90% accuracy with 80% efficiency. Mumbai Legend needs the near-perfect bonus, the coin objective and a combo of at least 12. Both endings bank coins. Returning home mid-run abandons the attempt.

## Language and sound

Marathi is the default dialogue language. The player can switch to English. The interface uses English controls and bilingual signs. The 52 contextual pairs and ten event messages include rain, crowd, stamina, deadline and record reactions. The dialogue picker avoids immediate repeats when alternatives exist. A separate [voice bank](DIALOGUE_DATABASE.md) supplies offline Marathi, English and Hindi audio and subtitles.
