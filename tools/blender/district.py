# A shop bay is 8 m wide. The facade looks out along +Z.
def pot(x,y,z):
    rod((x,y,z),(x,y+.241,z),.126,'cf522f',.176,8)
    for j in range(4): oval((x+r(-.131,.131),y+r(.24,.483),z),(.132,.211,.151),pick([green,leaf,'2a944f']),6,r(-.83,.83),flat=True)
for variant,(c,a,h) in enumerate([('fed47b','cc3332',3),('ff8a65','007d88',4),('61bcb9','ec4825',2),('8bbbe1','265d9c',5),('ffc899','8f2c59',3),('ffaf37','08765a',1)]):
    top=3.65+h*2.87
    box((0,top/2,-3.424),(7.992,top,6.79),c)
    box((0,top,-3.4),(8.133,.243,7.341),white)
    box((0,top+.314,-.039),(7.98,.509,.252),c)
    rod((1,top,-1.571),(1,top+1.68,-1.571),.86,ink,n=12)
    for j in range(3): rod((1,top+.24+j*.586,-1.571),(1,top+.331+j*.586,-1.571),.89,'394352')
    for floor in range(h):
        y=3.63+2.87*floor
        balcony=(variant+floor)%3!=1
        box((0,y,-.017),(8,.159,.39),white)
        for j in range(3):
            x=(j-1)*2.55
            box((x,y+1.347,.008),(1.782,2.126,.139),cream)
            box((x,y+1.341,.091),(1.582,1.938,.089),glass)
            box((x,y+1.491,.136),(.988,1.411,.023),'4484a4' if (j+floor)%2 else '2c577a')
            box((x,y+1.339,.149),(.072,1.917,.08),white)
            box((x,y+1.918,.148),(1.623,.073,.069),white)
            box((x,y+2.394,.225),(2,.133,.548),white)
            if not balcony and j!=2:
                box((x+.744,y+.556,.312),(.761,.561,.421),white)
                rod((x+.681,y+.556,.533),(x+.681,y+.556,.559),.214,steel,n=10)
        if balcony:
            box((0,y+.116,.426),(7.76,.221,1.133),cream)
            box((0,y+.396,.889),(7.721,.46,.154),c)
            for t in [.779,1.084]: box((0,y+t,.92),(7.727,.066,.06),ink)
            for j in range(19): box((j*.42-3.78,y+.829,.904),(.043,.53,.045),ink)
            pot(-3.351,y+ .626,.892)
            pot(2.692,y+.626,.892)
            if floor%2==0:
                line([(-2.4,y+2.31,.771),(0,y+1.928,.771),(2.4,y+2.31,.771)],.015,ink,5)
                for k in range(4): box((-1.1+.631*k,y+1.66+.12*abs(k-1.5),.758),(.562,.677,.049),pick([mint,red,gold,'f45c92',white]),0,.12*(k-1.5),'Z')
    for s in [-1,1]:
        box((s*3.836,1.81,.124),(.345,3.623,.621),cream)
        box((s*3.726,1.702,.398),(.166,3.188,.103),a)
        box((s*1.816,1.254,.069),(3.447,2.54,.169),ink)
        box((s*1.816,1.249,.158),(3.289,2.406,.06),glass)
        for k in range(4):
            box((s*1.82,.468+.46*k,.194),(3.279,.074,.12),brown)
            for q in range(6):
                if r(0,1)>.28: box((s*(.521+.492*q),.676+.46*k,.197),(.373,.334,.099),pick([orange,cream,red,green,steel,mint]))
    box((0,3.142,.289),(7.632,.946,.451),a,.058)
    for yy in [2.732,3.549]: box((0,yy,.516),(7.421,.032,.033),cream)
    for j in range(16):
        x=-3.375+.45*j
        col=a if j%2==0 else white
        box((x,2.542,.731),(.45,.084,1.207),col,0,.266)
        box((x,2.317,1.31),(.45,.225,.089),col)
        oval((x,2.218,1.31),(.224,.092,.051),col,8)
    box((0,.46,.512),(6.309,.906,.699),a)
    box((0,.942,.531),(6.483,.124,.91),cream)
    pot(3.4,.11,.865)
    export('environments/bay'+str(variant))

for style in [0,1]:
    if style==0:
        rod((0,0,0),(.181,3.587,.11),.212,brown,.116)
        for j in range(5):
            t=j*2*pi/5
            rod((.11,2.398,0),(1.135*cos(t),3.843,1.135*sin(t)),.109,brown,.069)
        for j in range(20):
            rad=r(.04,1.66); t=j*2.4
            y=r(4.789,5.787)-rad*.719
            size=r(.745,1.258)
            oval((rad*cos(t),y,rad*sin(t)),(size,size*.926,size),pick(['6abc37','86d934','49bb53','2d9b55'] if y<4.8 else ['a4dd2b','7fcc36']),8,t,flat=True)
    else:
        for j in range(16): rod((j*.055,j*.378,0),((j+1)*.055,(j+1)*.378,0),.184,'a66843',.15)
        for j in range(15):
            t=j*2.4; start=(.88,6.05,0)
            end=r(-1.4,1.65); col=pick(['318e48','509e28','78c731','1faa64'])
            for k in range(7):
                u=(k+1)/7
                v=(.88+cos(t)*2.91*u,6.05+u*end+3.5*u*(1-u),sin(t)*2.91*u)
                rod(start,v,.064+.18*sin(u*pi),col,.035+.205*sin((u+.063)*pi),5)
                start=v
    export('environments/'+['tree','palm'][style])

def stall(tea):
    c=mint if tea else red
    for x in [-.852,.852]:
        wheel(x,.316,0,.312,.042)
        rod((x,.433,-.38),(x,2.214,-.38),.043,steel)
        rod((x,.473,.398),(x,.982,.398),.042,ink)
    box((0,.701,0),(1.89,.547,.888),c,.042)
    box((0,1.005,0),(2.03,.112,1.103),cream,.032)
    for x in range(8):
        box(((x-3.5)*.277,2.276,0),(.279,.133,1.448),white if x%2 else c,0,.166)
        box(((x-3.5)*.277,2.096,.69),(.279,.178,.068),white if x%2 else c)
    for j in range(3):
        if tea:
            a=j*.58-.56
            rod((a,1.073,-.113),(a,1.513,-.113),.206,steel)
            oval((a,1.538,-.113),(.221,.053,.221),white)
            oval((a,1.618,-.113),(.055,.048,.055),black)
            for x in [-.1,.1]: rod((a+x,1.06,.276),(a+x,1.265,.276),.056,brown,.081)
        else:
            x=j*.608-.601
            box((x,1.147,0),(.584,.187,.87),brown)
            for i in range(19):
                oval((x+r(-.189,.189),1.246+r(0,.132),r(-.313,.313)),(.114,.106,.103),[leaf,red,gold][j],6,flat=True)
    export('props/'+('chai_stall' if tea else 'cart'))
stall(True); stall(False)
for s in [-1,1]:
    rod((s*5.4,0,0),(s*5.4,7.19,0),.122,'3b6177')
    rod((s*5.4,5.32,0),(s*4.17,6.695,0),.086,'3b6177')
    box((s*4.119,6.604,0),(.841,.191,.356),gold,.07)
    for j in range(4): rod((s*5.4,j*.34,0),(s*5.4,j*.34+.191,0),.153,gold)
    for k in range(8):
        x=k*.675;y=5.68+.023*x*x
        rod((s*x,y,0),(s*(x+.675),5.68+.023*(x+.675)**2,0),.018,ink,n=5)
        # Fabric pennants
        x+=.33
        col=[orange,sky,red,gold,mint][(k+int(s))%5]
        pts=[vertex((s*(x+a),5.68+.023*(x+a)**2-b,z),col) for a,b,z in [(-.27,0,0),(.27,0,0),(.047,.516,.043),(0,.005,.035)]]
        for tri in [(0,1,2),(2,1,3),(0,2,3),(1,0,3)]: face([pts[i] for i in tri])
export('environments/festival')
rod((0,0,0),(0,4.812,0),.079,ink)
box((0,3.48,0),(.657,1.812,.368),ink,.113)
for j,col in enumerate([green,'ad6c2b','ff4431']):
    oval((0,2.919+j*.558,.183),(.223,.223,.091),col)
    box((0,3.145+j*.558,.278),(.513,.061,.365),black)
export('props/signal')

# Station arch and ticket windows
for s in [-1,1]:
    box((s*8.42,3.21,0),(8.823,6.424,8.433),'eb995b')
    for j in range(5):
        x=s*(4.3+1.86*j)
        box((x,3.1,4.32),(.385,6.24,.593),cream)
        box((x,1,4.35),(.411,2,.606),'ba4130')
        if j<4:
            box((x+s*.94,1.727,4.258),(1.512,1.392,.163),glass)
            for k in range(5): box((x+s*(.366+k*.287),1.826,4.378),(.026,1.238,.062),steel)
            box((x+s*.94,1.083,4.538),(1.651,.161,.659),white)
    box((s*8.18,2.97,4.33),(7.036,.722,.134),red)
    box((s*8.18,3.61,4.661),(8.222,.239,1.593),white)
box((0,5.633,0),(26.332,1.971,8.953),cream)
box((0,6.783,0),(27.42,.369,10.631),'1b78a4')
box((0,5.623,4.594),(12.236,1.878,.32),ink,.065)
box((0,5.621,4.78),(12.073,1.708,.119),gold)
for s in [-1,1]:
    for j,col in enumerate([red,white]):
        rod((s*7.911,5.603,4.469+j*.124),(s*7.911,5.603,4.572+j*.124),.853-j*.188,col,n=24)
    box((s*7.911,5.593,4.765),(2.218,.443,.104),'1b4984')
export('environments/station')
for s in [-1,1]:
    box((s*3.91,2.796,0),(.237,5.596,.274),steel)
    rod((s*3.91,3.171,0),(s*1.611,5.251,0),.126,steel)
    rod((s*3.91,3.786,0),(s*5.211,5.369,0),.093,steel)
    box((s*3.91,.676,0),(.373,1.354,.394),'c74a32')
    rod((s*3.65,4.386,.254),(s*3.65,4.19,.843),.084,cream,.259)
    rod((s*3.65,4.19,.843),(s*3.65,4.18,.866),.204,ink)
box((0,5.46,0),(11.26,.255,.337),steel)
for j in range(14):
    box(((j-6.5)*.801,5.717,0),(.822,.146,8.01),'277598' if j%2 else '2b89ab')
for s in [-1,1]:
    box((s*2.189,5.312,0),(.184,.071,2.583),'fffde5')
export('environments/shelter')
for s in [-1,1]:
    box((.633*s,.348,0),(.13,.689,.404),ink,.027)
    rod((.633*s,.427,-.167),(.633*s,1.01,-.266),.048,ink)
for j in range(3):
    box((0,.532,j*.169-.138),(1.799,.096,.144),'e5763e',.022)
    box((0,.691+j*.145,-.172-j*.032),(1.799,.124,.094),'df7139',.022)
export('props/bench')
