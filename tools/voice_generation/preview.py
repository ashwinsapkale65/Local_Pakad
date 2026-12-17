"""Create a short Marathi listening reel from the same OGG files used in game."""
import json
from pathlib import Path
import numpy as np
import soundfile as sf

root=Path(__file__).resolve().parents[2]
rows=json.loads((root/"resources/dialogues/lines.json").read_text("utf8"))
clips={row["id"]:root/row["audio"]["mr"][6:] for row in rows}
out=[]
for name in ("home_mother_01","leave_man_01","start_woman_01","boss_boss_01",
             "chat_tea","reply_tea","change2_announcer_01","board_man_01"):
    wave,rate=sf.read(clips[name])
    assert rate==24000
    out.extend([wave,np.zeros(9100)])
(root/"build").mkdir(exist_ok=True)
sf.write(root/"build/LocalPakad-Marathi.wav",np.concatenate(out),24000,subtype="PCM_16")
