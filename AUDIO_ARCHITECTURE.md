# Offline audio architecture

[Sound](scripts/managers/sound.gd) owns a [VoiceOverManager](scripts/audio/voice.gd), a pool of short cue players, four world-space effect sources and reusable loop players. [Game](scripts/core/game.gd) routes scene changes and gameplay signals to the [dialogue director](scripts/audio/director.gd). Its private [RailwayAnnouncementManager](scripts/audio/railway.gd) maps schedule, train and platform state to pre-recorded clips. There are no global speech singletons or gameplay calls to synthesis services.

## Speech arbitration

Only one spoken line plays at a time. The manager switches between a dry player and a 3D source. Nearby actors supply conversation positions. The railway controller selects the nearest of seven speaker positions, with a dedicated reverb bus. Early notices well outside the station and the onboard next-stop message play directly. Conversations use the proximity and visibility list already maintained by the crowd manager. The voice role is a casting choice for the exchange and may differ from the nearby character mesh.

A bounded queue holds at most five pending entries. The selector filters by cast and event, avoids repeating the previous choice when alternatives exist and applies cooldowns, probability and optional reduced frequency. Expired messages are dropped. A request of priority 55 or higher can interrupt a lower-priority line. An active line at 80 or above is protected within its scene. Important calls clear trivial pending reactions. Scene transitions, explicit skips and disabling audio cancel the previous scene's playback. Pausing holds playback and queue timing.

Music and ambient loops fade down by up to 9 dB during speech. Short effects use smaller reductions. Station chimes and speech share the PA volume setting. The screen uses a separate, high-contrast caption panel with the speaker name and shaped Baloo 2 text.

## Loading

The manager keeps at most ten recent streams and warms up platform changes, a safety message and an opening line at run start. On scene changes it releases the queue and cache. The playing stream may retain its own reference. Audio is mono Ogg Vorbis. A missing translated file falls back to Marathi. If both files are missing the subtitle remains for the stored duration. Audio never gates a player's ability to run or board.

The original five volume positions are preserved. Character and conversation slots are appended. [Save migration](scripts/managers/save.gd) fills absent preferences on older version 2 profiles and retires the old device speech flag. The player can select Marathi, English or Hindi without an installed system voice.

## Environment

[Layer synthesis](tools/voice_generation/layers.py) produces original engine, fan, wheel, hall, wet-road, thunder, splash, brake, footstep and indicator sounds. These join the existing street, entrance, bridge, platform, coach, rain and music loops. Trains and horns use positional effects. The textures are procedural approximations. There are no sampled public conversations or official railway recordings.
