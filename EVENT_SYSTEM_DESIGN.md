# Journey variation

[Segments](resources/segments.json) divide the original route into residential, crossing, commercial, market, approach, ticket, entrance, stairs, bridge, platform and boarding areas. [Segment generation](scripts/managers/segments.gd) uses a private Godot random number generator. The city reassigns existing street bays within their district and keeps intersections fixed. A journey varies conditions, row depth, lateral arrangement, pickups, time allowance, platform and approach time. Safe indices, at least 12 m between rows and clear stair landings constrain the result.

[Event data](resources/events.json) supplies the ID, title, trigger distance, relative weight and probability, duration, effect size, visual cue, sound, two messages, rank floor and cooldown. [RandomEventManager](scripts/managers/events.gd) draws eligible entries without replacement, applies the probability check and rejects triggers too close to an accepted event. Only one message window runs at a time. One-shot route changes are decided before placement so the visible path stays consistent. Forced event lists are a test option.

| Event | Effect |
| --- | --- |
| Boss calling | A ring and message. No phone input. |
| Signal delay | Extends the red phase at the first crossing. |
| No autos | Replaces the ride shortcut with chai. |
| Slow walkers | Adds a slow group and preserves a free lane. |
| Crowd surge | Increases active pedestrian density temporarily. |
| Delayed | Adds six seconds and lengthens the train approach. |
| Platform change | Switches the signed side before entering the building. |
| Pass forgotten | Requires the ticket pad. |
| Extra queue | Changes the entrance gap to the right. |
| Final call | Adds an urgent countdown pulse and railway cue. |

The seed, mode, effective difficulty and weather and crowd overrides determine a repeatable route. The last four outcomes can move the effective rank by one step. Rush Hour raises the pressure for non-beginners. The director can ease a tight finish at low ranks. Dialogue choices, confetti and the precise timing of input and motion are independent of the seed.

Use `-- --seed=835` after the Godot arguments. For a controlled test, use `tests/conditions.gd`, which sets the options and event IDs explicitly. The default test fixture in `tests/playthrough.gd` retains the original coin route to catch regressions.
