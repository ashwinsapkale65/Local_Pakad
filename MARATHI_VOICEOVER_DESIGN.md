# The voices of Local Pakad!

The game starts in Marathi. A short exchange between the commuter and their mother plays before the countdown. The script pairs each reminder with a matching reply, including separate wording for Meera. Skip moves straight to the run. Use **Settings → Voices → Home scene** to skip future introductions.

## Cast

[Cast data](resources/voice_profiles/cast.json) defines names in three languages, model speaker IDs, rate, pitch factor, style, volume, subtitle colour and the IDs of the recordings. Arjun, Sahil and Dev share the male commuter. Meera uses the female commuter. The mother reuses the Meera mesh in the home scene.

| Role | Marathi label | Delivery |
| --- | --- | --- |
| Male office commuter | प्रवासी | Quick and optimistic, softer when tired |
| Female office commuter | प्रवासी | Higher and brisk, with matching replies at home |
| Announcer | उद्घोषणा | Measured platform calls with a small amount of reverb |
| Auto driver | रिक्षाचालक | Friendly invitation during the ride |
| Boss | साहेब | Low, dry reminders over a phone cue |
| Mother | आई | Warm reminders by the door |
| Chai vendor | चहावाला | Bright calls near the street stalls |
| Student | विद्यार्थिनी | Conversational, curious |
| Senior | काका | Slower answers and observations |
| Railway staff | कर्मचारी | Plain directions at gates and crossings |
| Narrator | मार्गदर्शक | Short hints |

There are 11 roles. Marathi and Hindi each use two base speakers with timing and pitch changes. English uses 11 speaker IDs. Emotion comes from the writing, punctuation, speed and pitch. The models do not reproduce the full expressive range of a recorded cast.

## What the player hears

Casual lines have short windows. Coins get an opportunity every ninth pickup. Sprints, fatigue, rain and crowds have context gates. A nearby vendor or two passing commuters can speak during a gap. The boss never needs a response. Platform changes take precedence over casual talk. The commuter has distinct responses for correct stairs, wrong stairs, catching the train, missing it, finishing and breaking a record.

The ticket lane, crossing holds, two stair choices and stationary boarding rules remain unchanged. The train and timetable are fictional. The only playable station in this checkout is Kopar Khairane. Ten station identity messages are recorded. The other nine stay inactive. A separate next-stop message names Ghansoli from the departing coach and does not load another station.

## Accessibility

**Settings → Volumes** has separate controls for master, music, effects, ambience, character speech, station PA and conversations. **Settings → Voices** selects the spoken and written languages independently, subtitle size and visibility, dialogue frequency, background conversation mute and home scene. The original Display dialogue setting controls the brief reaction text separately. Essential gameplay directions remain visible when captions are off.

The [home scene](docs/screenshots/speech_home.png), [boss call](docs/screenshots/speech_boss.png), [platform change](docs/screenshots/speech_change1.png) and [voice controls](docs/screenshots/voice_settings.png) are Godot captures. The subtitles use the existing Baloo 2 font and wrap by measured word width.
