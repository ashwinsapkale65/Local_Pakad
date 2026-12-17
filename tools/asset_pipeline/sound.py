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
bake('horn',[368,458,368],.122,.63)
bake('ring',[880,1175,880,1175],.117,.58)
bake('smart',[523,659,784,988],.103,.61)
bake('umbrella',[392,784,659,784],.091,.59)
bake('dash',[177,243,320],.095,.8,1.9)
bake('final',[659,784,988,1046,1318,1568,2093],.184,.39)
bake('miss',[440,415,349,311,261],.203,.61,-.2)

def loop(key, duration=4):
    tau=math.tau
    low=air=0
    buf=bytearray()
    for i in range(round(rate*duration)):
        t=i/rate
        noise=random.uniform(-1,1)
        low+=.035*(noise-low)
        air+=.38*(noise-air)
        value=low*.31
        if key=='rain':
            value=(air*.63+low*.52)*(.88+.12*math.sin(t*tau*.75))
        elif key=='music':
            step=t*4
            j=int(step)
            b=step-j
            hz=[392,0,494,587,0,494,0,330,392,0,440,0,392,330,294,0,
                392,494,587,0,659,587,494,0,440,0,330,392,294,0,0,0][j%32]
            phase=hz*b*tau/4
            value=(math.sin(phase)+.29*math.sin(phase*2))*math.exp(-4.1*b)*.37
            bass=[98,82,110,73][(j//8)%4]
            value+=math.sin(bass*tau*t)*.19*(1-b**2)*math.sin(b*math.pi)
            value+=math.exp(-13*b)*(math.sin((33-b*11)*b*tau)*.58 if j%4==0 else noise*.101)
        else:
            base={'street':69,'entrance':104,'bridge':121,'platform':83,'coach':56}[key]
            value+=math.sin(tau*(base*t+.35*math.sin(t*tau/2)))*.08+low*.41
            # Formant-like voices at different pitches, modulated by syllabic envelopes.
            for k in range(7):
                syllable=.5+.5*math.sin(tau*(t*(1.5+k*.25)+k*.307))
                freq=(k%3+1)*114+k*17
                value+=.014*syllable*math.sin(tau*(t*freq+math.sin(tau*(t+k*.19))))
            if key in ('platform','coach'): value+=.16*math.sin(t*97)*math.exp(-24*(t%.5))
            if key=='street': value+=.086*math.sin(tau*(t*88+math.sin(tau*t*.25)*7))
        value*=min(1,t*80,(duration-t)*80)
        buf.extend(struct.pack('<h',int(30000*max(-1,min(1,value)))))
    with wave.open(str(root/(key+'.wav')),'wb') as out:
        out.setparams((1,2,rate,0,'NONE','NONE'))
        out.writeframes(buf)
for key in ('music','street','entrance','bridge','platform','coach','rain'):
    loop(key,8 if key=='music' else 4)
