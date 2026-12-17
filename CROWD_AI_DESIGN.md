# Crowd and street traffic

The runner has three lanes. Independent background walkers use pavement sections, ticket lines, staircase edges and platform waiting spots. Separating those routes keeps every generated obstacle row solvable. The pedestrians and groups in the runner lanes are simulated separately because their visible depth must match their collision bounds.

## People

[Profiles](resources/crowd.json) define nine roles. Each profile supplies model, walking speed, dwell time, personal space, reaction time, waiting pose and optional accessory. [CrowdManager](scripts/managers/crowd.gd) assigns destinations, heading, size, starting phase and speed variation. [NPCController](scripts/environment/npc.gd) follows two-point waypoints. It slows behind nearby walkers, eases the turn at a destination and glances toward a nearby runner.

Office workers, students, seniors, everyday commuters, staff, vendors, delivery riders, tourists and dabbawalas share four base skins. Selected roles use a cap, sunglasses, delivery pack or lunch tins. Rain adds umbrellas or raincoats. A surge temporarily reveals more of the prepared crowd.

Morning, office, heavy, evening and weekend profiles control density, speed, reverse flow and queue lengths. The selected challenge and quality modify the active set. Cutoffs are 20, 31 and 43 metres on Low, Medium and High. Nearby poses use accumulated intervals of at least 30 ms. Distant walkers update at intervals of about 110 ms. Train passengers use dedicated paths tied to the controller's exit and boarding windows.

This is waypoint simulation with local separation. It does not solve arbitrary paths through an entire station. People at ticket windows occupy spaced queue slots. They do not transact individually, and groups can occasionally clip scenery or pop into view near a distance cutoff.

## Traffic

Two pedestrian crossings are centred at 88 m and 248 m. The [traffic manager](scripts/managers/traffic.gd) leases eight vehicle types from per-model pools. Each direction has a queue along a straight lane. [VehicleController](scripts/environment/vehicle.gd) accelerates toward a varied speed, brakes for the stop line or preceding rear bumper and leaves a gap for the next vehicle. Red lamps indicate braking. The evening and rain presets enable headlight meshes.

Traffic receives advance warning of the runner. Vehicles already in the crossing must clear before the walk signal changes. A red crossing holds the runner on the approach. Waiting is automatic and gives no score. The flow tests check separation, stopping and an empty crossing over twelve seeds.
