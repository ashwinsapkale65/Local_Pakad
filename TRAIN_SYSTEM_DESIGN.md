# Station navigation and the Thane local

All times, routes and platform assignments in the game are fictional. [Timetable](resources/timetable.json) configures the display, approach distance, velocity, travel and door times. The schedule manager in [game.gd](scripts/core/game.gd) owns the run deadline and passes the berth side and timing variation to the [train controller](scripts/environment/train.gd).

## Route

The entrance has three passages and ticket windows. The verifier briefly checks the pass around 318 m. A forgotten pass requires the left ticket pad for 0.72 seconds. Passing the green marker issues the substitute ticket. The two bridge decisions are at 339 and 376 m. Take the left flight for Platform 1 and the right for Platform 2. Choosing the other side holds the runner at the landing, counts a mistake and leaves steering active. A central rail separates the stair flights. The platform is an island with a track on each side.

A platform change updates the signs, HUD, train side, boarding mark and final coin route. The station uses a common entrance building and bridge deck. The two flights are parallel branches inside the existing footprint.

## Motion and boarding

The train approaches on a straight track, enters the arriving and stopping states, and finishes braking at the berth. Opening doors must reach full travel. Passengers exit first. The boarding state follows. AI passengers use vestibules away from the player marker. The HUD waits if the train has not finished opening.

The final gate checks time, ground contact, lane, ticket, both staircase decisions, door opening, train phase, berth position and zero speed. Once accepted, the player walks inside. The train remains stopped during entry and celebration. Closure immediately disables boarding. The controller accelerates only after the doors reach zero opening and eventually marks the train departed. A timeout ends play even if the player is in the wrong lane with a train present.

[Rail tests](tests/rail.gd) exercise both sides, phase order, door interlocks, departure, ticket recovery and wrong-route behaviour. The train is a six-coach visual simulation with scripted motion, wheel accents and sliding panels. The departure time is a game deadline. There is no connection to real train operations.
