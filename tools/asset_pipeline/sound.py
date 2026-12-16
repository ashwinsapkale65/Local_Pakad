"""Synthesize the short mono cues with a plucked harmonic envelope."""
import math, struct, wave, random
from pathlib import Path
root=Path(__file__).resolve().parents[2]/'assets'/'audio'
rate=24000
random.seed(3)
def bake(key,notes,beat=.088,decay=1,sweep=0):
    data=[]
    for i in range(int((len(notes)+1.35)*beat*rate)):
        value=0
        for j,hz in enumerate(notes):
            t=i/rate-beat*j
            if t<0 or t>2.31*beat: continue
            env=min(1,t*355)*math.exp(-t*decay*3.2/beat)*min(1,(2.31*beat-t)*156)
            p=math.tau*hz*(1+t*sweep)*t
            note=math.sin(p)+.28*math.sin(2*p)+.165*math.sin(3*p)
            if key in ['step','trip']: note=.5*note+random.uniform(-.85,.85)
            value+=note*env
        data.append(struct.pack('<h',int(max(-1,min(1,value*.56))*32767)))
    with wave.open(str(root/(key+'.wav')),'wb') as out:
        out.setparams((1,2,rate,0,'NONE','NONE'))
        out.writeframes(b''.join(data))
bake('coin',[988,1480],.068,.65)
bake('tap',[632],.082,.8,3)
bake('trip',[170,126,83],.081,1,-1.9)
bake('chai',[587,740,988],.116,.77,1.6)
bake('pav',[440,659,880,1319],.076,.751)
bake('time',[1175,880,1175,1568],.132,.52)
bake('focus',[986,740,494,370],.161,.42,-.64)
bake('ride',[294,370,294],.122,.45,.58)
bake('won',[523,659,784,1046,784,1046,1318,1568],.112,.494)
bake('late',[494,466,440,294],.214,.55,-.58)
bake('jump',[270,410],.118,.82,2.7)
bake('step',[86],.066,1.46)
bake('station',[784,659,523,659],.223,.47)
bake('train',[296,371,296,371],.215,.41)
