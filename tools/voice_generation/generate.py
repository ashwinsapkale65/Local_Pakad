"""Offline batch synthesis. All paths are relative to the Godot checkout."""
import argparse
import hashlib
import json
import logging
from pathlib import Path
import sys
import time
import numpy as np
import soundfile as sf
import soxr

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "resources/dialogues"
RATE = 24000
read = lambda p: json.loads(p.read_text(encoding="utf8"))
cast = read(ROOT / "resources/voice_profiles/cast.json")
story = "--story" in sys.argv
if story: sys.argv.remove("--story")
script = "story.json" if story else "lines.json"
rows = read(DATA / script)
styles = {"energetic":1.04,"anxious":1.045,"sad":.91,"tired":.94,"relieved":.96,"urgent":1.035}
models = {}


def synthesize(root, lang, text, speaker, speed, seed):
    if lang == "en":
        if lang not in models:
            sys.path.insert(0,str(Path(__file__).resolve().parent))
            from english import English
            models[lang]=English(root/"piper")
        return models[lang].say(text,speaker,speed*.92)
    if lang not in models:
        directory = root / {"mr":"marathi","hi":"hindi"}[lang]
        sys.path.insert(0, str(directory))
        from indic_tiny_tts.export.onnx_infer import TinyTTSOnnx
        models[lang] = TinyTTSOnnx.from_pretrained(str(directory), threads=3)
    m = models[lang]
    if m.lang != lang or speaker not in m.voices:
        raise ValueError("Model or speaker mismatch")
    a = m.synthesize(text, voice=speaker, speed=speed, seed=seed)
    return a, m.sample_rate


def master(x, sr, pitch):
    x = np.array(x,dtype=np.float32)
    if x.ndim==2:
        x=x.mean(axis=1)
    if not np.isfinite(x).all() or not len(x) or abs(x).max()<.001:
        raise ValueError("No usable speech")
    x=soxr.resample(x, sr*pitch, RATE)
    ix=np.flatnonzero(abs(x)>abs(x).max()*.018)
    x=x[max(0,ix[0]-1200):ix[-1]+2200]
    if not .32*RATE<len(x)<18*RATE:
        raise ValueError("Invalid duration")
    x-=x.mean()
    x[:160]*=np.linspace(0,1,160)
    x[-240:]*=np.linspace(1,0,240)
    x*=.104/max(.001,float(np.sqrt(np.mean(x*x))))
    return .94*np.tanh(x/.94)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--languages", nargs="+",choices=["mr","hi","en"],default=["mr","hi","en"])
    parser.add_argument("--models", type=Path, default=ROOT/".dev/tts")
    parser.add_argument("--manual",type=Path,default=ROOT/".dev/recordings")
    parser.add_argument("--character",choices=list(cast))
    parser.add_argument("--ids",nargs="+")
    parser.add_argument("--speed", type=float, default=1)
    parser.add_argument("--format",choices=["ogg","wav"],default="ogg")
    parser.add_argument("--force",action="store_true")
    parser.add_argument("--merge",action="store_true")
    opt=parser.parse_args()
    logs=ROOT/("docs/audio/story" if story else "docs/audio")
    logs.mkdir(parents=True,exist_ok=True)
    if opt.merge:
        merged={}
        for lang in ("mr","hi","en"):
            entries=read(logs/f"{lang}.json")
            for row in rows:
                item=entries[row["id"]]
                assert item["path"]==row["audio"][lang]
                f=ROOT/item["path"][6:]
                assert hashlib.sha256(f.read_bytes()).hexdigest()==item["sha256"]
                merged.setdefault(row["id"],{})[lang]=item["seconds"]
                if lang=="mr": row["subtitle_duration"]=item["seconds"]
        (DATA/("story_durations.json" if story else "durations.json")).write_text(json.dumps(merged,indent=1)+"\n",encoding="utf8")
        (DATA/script).write_text(json.dumps(rows,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
        print(len(merged),"lines verified in all languages")
        return
    errors=0
    for lang in opt.languages:
        report=logs/f"{lang}.json" if opt.format=="ogg" else logs/f"{lang}_wav.json"
        entries=read(report) if report.exists() else {}
        log=logging.getLogger(lang)
        log.setLevel(logging.INFO)
        log.addHandler(logging.FileHandler(logs/f"{lang}.log",encoding="utf8"))
        seen={}
        ids=set()
        for row in rows:
            name=row["id"]
            if name in ids: raise ValueError("Duplicate ID "+name)
            ids.add(name)
            who=row["character"]
            if opt.character and who!=opt.character or opt.ids and name not in opt.ids: continue
            profile=cast[who]
            manual=next((opt.manual/lang/(name+"."+ext) for ext in ("wav","flac","ogg")
                         if (opt.manual/lang/(name+"."+ext)).exists()),None)
            source=hashlib.sha256(manual.read_bytes()).hexdigest() if manual else "piper-libritts-r" if lang=="en" else "indic-tiny-tts"
            speed=profile["rate"]*styles.get(row["emotion"],1)*opt.speed
            speaker=profile["voice_id"][lang]
            key=hashlib.sha256(repr((source,lang,row[lang],speaker,speed,profile["pitch"])).encode()).hexdigest()
            path=ROOT/row["audio"][lang][6:]
            if opt.format=="wav": path=ROOT/".dev/voice-review"/lang/(name+".wav")
            path.parent.mkdir(exist_ok=True,parents=True)
            old=entries.get(name,{})
            if not opt.force and old.get("fingerprint")==key and path.exists() and old["sha256"]==hashlib.sha256(path.read_bytes()).hexdigest():
                seen[key]=path
                continue
            for attempt in range(3):
                try:
                    if key in seen:
                        log.info("Duplicate %s uses %s",name,seen[key].name)
                        path.write_bytes(seen[key].read_bytes())
                    else:
                        if manual: samples,sr=sf.read(manual,dtype="float32")
                        else: samples,sr=synthesize(opt.models,lang,row[lang],speaker,speed,int(key[:8],16)+attempt)
                        y=master(samples,sr,1 if manual else profile["pitch"])
                        if opt.format=="ogg": sf.write(path,y,RATE,format="OGG",subtype="VORBIS",compression_level=.58)
                        else: sf.write(path,y,RATE)
                    verify,fs=sf.read(path,dtype="float32")
                    assert fs==RATE and np.isfinite(verify).all() and np.std(verify)>.008
                    entries[name]=dict(source=source,manual=bool(manual),fingerprint=key,
                        sha256=hashlib.sha256(path.read_bytes()).hexdigest(),seconds=round(len(verify)/fs,3),
                        path="res://"+path.relative_to(ROOT).as_posix(),bytes=path.stat().st_size)
                    seen[key]=path
                    log.info("Ready %s %.2fs",name,len(verify)/fs)
                    if len(entries)%10==0: print(lang,len(entries),flush=True)
                    report.write_text(json.dumps(entries,indent=1),encoding="utf8")
                    break
                except Exception:
                    log.exception("Failure %s attempt %d",name,attempt+1)
                    if attempt==2: errors+=1
                    time.sleep(.2)
            if errors>=3: raise RuntimeError("Check "+lang+".log")
    if errors: raise RuntimeError(f"{errors} failed clips")


if __name__=="__main__":
    main()
