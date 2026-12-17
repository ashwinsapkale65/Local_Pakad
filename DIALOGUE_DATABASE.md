# Dialogue data

[lines.json](resources/dialogues/lines.json) contains 224 playable records and 156 distinct Marathi strings. Male and female performances of the same sentence count once in the distinct-text total. All records have English and Hindi versions. The 52 older short HUD reactions in [dialogue.json](resources/dialogue.json) are separate and excluded from these counts.

## Fields

| Key | Meaning |
| --- | --- |
| id | Stable recording name and key for duration and generation reports |
| character | Role in [cast.json](resources/voice_profiles/cast.json) |
| mr, hi, en | Original Marathi and its two translations |
| audio | Godot resource paths by language |
| trigger | Event tag consumed by the speech director |
| priority | Larger numbers play first |
| cooldown | Minimum interval in seconds for the same trigger |
| probability | Chance when the trigger is eligible |
| emotion | Performance hint for generation |
| subtitle_duration | Marathi duration in seconds, also used for silent fallback |
| topic | Pairs a conversation opener and reply |
| station | Limits a station identity to its own location |

[durations.json](resources/dialogues/durations.json) stores actual decoded lengths by ID and language. During playback, captions remain tied to the active audio player. Timing data also drives clip-length validation.

## Editing

For another variation of an existing trigger, duplicate its row with a new ID and three matching filenames. Add the ID to the role's files list. Keep the same character and trigger for an alternative reading. Write numbers as spoken words. For a paired conversation add matching chat and reply topics. A completely new gameplay event needs a call from its owner. The [generation guide](VOICE_GENERATION_GUIDE.md) describes synthesis, recording replacement and import.

Home reminders use paired indices 01–05. The route uses platform1, platform2, change1 and change2. The announcement controller reads the final platform from the current run. The two platform-change recordings deliberately omit a destination so the new number is clear.

The station identities are Kopar Khairane, Ghansoli, Airoli, Vashi, Thane, Ghatkopar, Kurla, Dadar, Andheri and CSMT. The station gate remains closed for locations without a playable scene. Before changing the fictional Thane schedule, update the destination, next-stop and delay texts and associated recordings as needed.
