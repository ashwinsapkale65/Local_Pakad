"""Original mono environmental layers. No field recordings."""
from pathlib import Path
import numpy as np
import soundfile as sf
root=Path(__file__).resolve().parents[2]/"assets/audio"
rng=np.random.default_rng(415)
fs=24000
def layer(name,t,y):
    p=root/(name+".ogg")
    p.parent.mkdir(exist_ok=True,parents=True)
    y=y/max(.001,abs(y).max())*.77
    sf.write(p,y*np.minimum(1,np.minimum(t,t[-1]-t)*25),fs,subtype='VORBIS')
def sine(f):
    return np.sin(np.pi*2*f)
def noise(n):
    return np.convolve(rng.standard_normal(len(t)),np.ones(n)/np.sqrt(n),"same")
t=np.arange(8*fs)/fs
phase=47*t+3*sine(.25*t)+.9*sine(.625*t)
layer('traffic/engine',t,(sine(phase*2)+.55*sine(phase*3)+.27*noise(20))*(.66+.31*sine(.125*t)))
layer('trains/fans',t,noise(12)*.55+sine(96*t)*.4+sine(191*t)*.24+.31*noise(65))
beat=np.exp(-np.minimum(t%.5,abs(t%.5-.135))*36)
layer('trains/rails',t,noise(56)*.32+beat*(noise(7)*.63+sine(127*t)+sine(74*t))+.24*sine(62*t))
layer('weather/road',t,(noise(15)*.58+noise(2)*.18)*(.52+.3*sine(.25*t)+.11*sine(.625*t)))
y=noise(44)*.14
for i in range(29):
    pitch=rng.uniform(104,235)
    syll=.5+.49*sine(t*rng.uniform(1.2,3.6)+i)
    y+=.14*syll**2*(.55+.4*sine(.375*t+i))*(sine(pitch*t+.53*sine(3*t))+sine(pitch*2*t+sine(6*t))*.33)
layer('ambience/hall',t,y)
t=np.arange(3*fs)/fs
layer('weather/thunder',t,(noise(240)+noise(78)*.37)*np.minimum(1,t*10)*np.exp(-t*1.3))
layer('trains/brake',t,(noise(3)*.45+sine(1425*t-90*t*t)*.13+sine(700*t-42*t*t)*.09)*np.sin(np.pi*t/3)**2)
t=np.arange(fs//2)/fs
layer('ui/indicator',t,(sine(t*659)*np.exp(-t*11)+sine((t-.158)*988)*(t>.158)*np.exp(-abs(t-.158)*9)))
layer('weather/splash',t,(noise(4)+noise(26))*np.minimum(1,t*80)*np.exp(-t*13))
layer('trains/stepstone',t,(noise(9)+sine(t*154))*np.exp(-t*38))
