# Art inventory

The project includes 46 Blender GLBs, 28 WAVs, ten OGG environmental sounds, 672 OGG speech clips, two fonts, three SVGs and three shaders. Godot places text over the sign meshes at runtime. No required gameplay asset is a missing download.

| Folder | Files and use |
| --- | --- |
| `assets/characters` | Arjun, Meera, Sahil and Dev. One 21-bone skin for Arjun and three 19-bone skins, about two metres high including stylized hair. Arjun has the blue shirt, watch and animated ID and backpack. |
| `assets/vehicles` | Black-and-yellow auto, red bus, scooter, motorcycle, taxi, car, delivery van and tempo. |
| `assets/trains` | Repeated white and purple coach with seats, bogies, window bars, destination recess, lights and separate sliding panels and wheel hubs. |
| `assets/environments` | Six shop and apartment bays, station entrance, platform canopy, festive lights, palm and broadleaf tree. |
| `assets/props` | Signal, chai stall, cart, bench, bags, barricade, overhead barrier, puddle, pothole, coin, chai, vada pav, focus glasses and clock. Also a cap, shades, coat, umbrella, lunch carrier and courier pack. Auto Ride reuses a scaled auto. |
| `assets/ui` | Baloo 2 and Lilita One with their licences, launcher art and adaptive icon layers. |
| `assets/audio` | Distinct power-up cues, tap, coin, trip, step, jump, station, train and ending jingles. Includes five zone loops, music, rain, a ringtone, a sprint accent and a horn. The [voice bank](DIALOGUE_DATABASE.md) adds three offline spoken languages. |
| `assets/materials` | Radial contact shadow, translucent route arrows and a wet road surface. Mesh colour gradients and paint are stored inside the GLBs. |

## Regeneration

Run from the project root. These commands overwrite the generated models and effects.

```powershell
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' --background --factory-startup --python-exit-code 1 --python tools/blender/build.py
python tools/asset_pipeline/sound.py
```

The Blender entry point builds mesh sections, skin weights and armatures, then runs `transport.py`, `district.py`, `extras.py` and `commute.py` in a shared modelling context. It maps Y-up author coordinates to Blender and exports glTF 2.0 with vertex colours. The scripts use metres and a fixed random seed. Reimport in Godot after regenerating.

## Remaining art work

The character state machine animates the rig at runtime. There are no baked animation clips or external texture atlases. Limb pieces use rigid weights and can show seams in extreme poses. The four characters share proportions. More varied crowd faces, cloth deformation, recorded ambience and custom music remain possible polish. The station uses a compact fictional layout and repeats shop bays and platform shelters. No architectural survey or train timetable is implied.

## Optional production upgrades

The simple handheld phone and screen-space rain streaks are built at runtime. Gloss on the wet street approximates reflections. The sound beds are synthesized stand-ins for recorded crowds and train interiors. For more variation, supply compatible two-metre skinned GLBs using the existing joint names and bind axes, plus original seamless WAV loops for the street, hall, bridge, platform and coach. Keep provenance and redistribution permission with any replacements. The current build needs no extra art downloads.
