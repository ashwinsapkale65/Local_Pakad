"""Original room kits and character costumes. Run independently from the street build."""
from pathlib import Path
src=Path(__file__).with_name("build.py")
exec(compile(src.read_text(encoding="utf8").split("for style in range(4): commuter(style)")[0],str(src),"exec"))
wood='b75d38'
walnut='632e2b'
sea='12878f'
teal='1fc6be'
ice='c9ecf2'
def planter(x,y,z,k=1):
    loft((x,y,z),[(0,.125*k,.125*k),(.24*k,.16*k,.16*k),(.28*k,.166*k,.166*k)],'ed7541')
    rod((x,y+.208*k,z),(x,y+.244*k,z),.16*k,cream)
    for i in range(10):
        a=i*2.4
        h=(.29+.28*(i%4)/4)*k
        v=(x+cos(a)*.185*k,y+.215*k+h,z+sin(a)*.162*k)
        rod((x,y+.25*k,z),v,.011*k,green)
        oval(v,(.082*k,.176*k,.053*k),[green,leaf,'008c67'][i%3],10,-cos(a)*.77)
def shell(work=False):
    box((0,1.4,-2.6),(13,10,.12),ice if work else 'ffc274')
    for i in range(22):
        for j in range(3):
            box((-5.25+i*.5,-.058,-1.4+j*2.74+(i%2)*.56),(.497,.11,2.734),pick(['98b9cc','abcad8']) if work else pick(['c9824e','da9160','e89e63']),.01)
    box((0,.109,-2.46),(11,.23,.08),ink if work else walnut)
    box((0,2.16,-2.44),(4.1,2.54,.09),ink,.055)
    box((0,2.16,-2.37),(3.98,2.42,.065),'64d1fa',.024)
    oval((1.21,2.85,-2.3),(.288,.288,.022),'fff09c',20)
    for j in range(11):
        x=-1.8+j*.36
        h=r(.34,1.65)
        box((x,.97+h/2,-2.305),(.35,h,.024),pick(['628eb7','469ab6','8cbbce']))
        for i in range(int(h/.2)):
            for s in [-1,1]: box((x+.074*s,1.065+.2*i,-2.28),(.082,.11,.016),pick(['ced6eb','457198','fff5b2']))
    for j in [-1.94,-.62,.62,1.94]: box((j,2.16,-2.23),(.048,2.46,.08),white)
    for j in [.97,2.77,3.34]: box((0,j,-2.2),(4,.054,.07),white)
    for j in range(5): box((0,1.1+j*.128,-2.14),(4,.019,.024),ink)
    box((0,.886,-2.12),(4.23,.154,.48),white,.034)
    for s in [-1,1]:
        if not work:
            for j in range(6):
                x=s*(1.47+j*.105)
                rod((x,.623,-1.89),(x,3.54,-1.89),.097,['c72847','f76357'][j%2])
                rod((x,1.94,-1.89),(x,2.02,-1.89),.101,gold)
        else:
            for j in range(5): box((0,3.25-j*.091,-2.02),(4,.06,.126),'3583a4',.02,-.26)
    box((0,3.75,-2.28),(11,.16,.5),sea if work else wood,.027)
def desk(x,z,w,h=.83):
    for s in [-1,1]:
        for u in [-1,1]:
            rod((x+s*(w/2-.07),.015,z+u*.34),(x+s*(w/2-.16),h,z+u*.25),.046,walnut,.064)
    box((x,h,z),(w,.101,.79),wood,.068)
    box((x,h+.055,z),(w+.012,.04,.81),cream,.03)
def mug(x,y,z,c):
    loft((x,y,z),[(0,.05,.05),(.12,.061,.061),(.129,.057,.057)],c,16)
    rod((x,y+.127,z),(x,y+.131,z),.047,walnut)
    line([(x+.045,y+.015,z),(x+.09,y+.025,z),(x+.093,y+.093,z),(x+.05,y+.106,z)],.013,c)
def computer(x,z,y):
    box((x,y+.03,z),(.31,.05,.24),ink,.027)
    rod((x,y,z),(x,y+.291,z),.041,steel)
    box((x,y+.39,z),(.83,.493,.092),ink,.041)
    box((x,y+.397,z+.05),(.778,.421,.016),'176c91',.015)
    for i in range(6):
        box((x-.27+i*.085,y+.33,z+.064),(.058,.056+i*.037,.015),[teal,sky,gold][i%3])
    box((x+.25,y+.49,z+.065),(.18,.033,.02),white)
    box((x,y+.035,z+.29),(.42,.048,.15),ink,.014)
    for i in range(9):
        for j in range(3): box((x-.17+.043*i,y+.061,z+.249+.042*j),(.034,.013,.031),steel)
def chair(x,z):
    for j in range(5):
        a=2*pi*j/5
        p=(x+.255*cos(a),.066,z+.255*sin(a))
        rod((x,.125,z),p,.032,ink)
        oval(p,(.05,.05,.042),black)
    rod((x,.12,z),(x,.48,z),.049,steel)
    box((x,.49,z),(.574,.144,.5),sea,.075)
    box((x,.832,z-.23),(.566,.647,.148),sea,.114,-.141)
    for y in [.71,.83,.95]:box((x,y,z-.142),(.39,.022,.01),teal)
def photo(x,y,z):
    box((x,y,z),(.68,.538,.09),walnut,.036)
    box((x,y,z+.052),(.602,.465,.02),white)
    box((x,y,z+.064),(.551,.41,.02),sky)
    for i in range(3):
        a=x+(i-1)*.144
        b=y-.044+.051*(i%2)
        oval((a,b-.102,z+.083),(.083,.094,.01),[sea,red,gold][i])
        oval((a,b+.017,z+.09),(.079,.089,.015),ink)
        oval((a,b,z+.107),(.065,.067,.012),'c77446')
        for s in [-1,1]:oval((a+s*.024,b,z+.12),(.009,.014,.004),ink,8)
def living():
    shell()
    desk(-1.57,-.3,1.49)
    for i in range(3):
        rod((-1.15,.91+i*.114,0),(-1.15,1.01+i*.114,0),.149,steel)
    box((-1.15,1.27,0),(.096,.049,.061),ink,.016)
    mug(-1.77,.91,-.08,teal)
    rod((-1.5,.9,-.339),(-1.5,.937,-.339),.209,white)
    for j in range(3): oval((-1.58+.072*j,.96,-.33),(.083,.048,.07),gold)
    planter(1.36,0,-.4,1.51)
    photo(-1.07,1.211,-1.919)
    box((2.45,.37,-1.25),(1.55,.69,.74),wood,.091)
    box((2.42,1.23,-1.49),(1.56,.93,.104),ink,.05)
    box((2.42,1.24,-1.424),(1.462,.82,.02),glass)
    for j in range(6):
        for s in [-1,1]:
            x=s*(j+.5)*.33
            h=3.257- .342*cos(x*1.61)
            oval((x,h,-1.64),(.096,.112,.095),orange if j%2 else gold)
            oval((x,h-.108,-1.64),(.041,.087,.043),leaf)
    export("environments/home/veranda")
def office():
    shell(True)
    desk(1.46,-.3,1.31)
    computer(1.49,-.5,.903)
    mug(1.116,.91,-.14,red)
    chair(1.41,-1.16)
    planter(-1.42,0,-.83,1.63)
    for x in [-2.65,2.65]:
        box((x,1.6,-1.91),(1.26,3.2,.25),ink,.08)
        for s in [-1,1]:box((x+.276*s,1.37,-1.73),(.539,2.74,.12),steel,.021)
        box((x,2.95,-1.76),(.46,.168,.079),gold,.02)
    for y in [2.79,2.968,3.14]: box((0,y,-1.69),(3.65,.19,.18),ink,.03)
    export("environments/office/lobby")
living()
office()

def bedroom():
    shell()
    box((1.37,.26,-.9),(1.15,.49,2.4),walnut,.12)
    box((1.37,.54,-.9),(1.22,.35,2.47),cream,.17)
    box((1.37,.69,-.57),(1.24,.21,1.99),sea,.11)
    for j in range(5):box((1.37,.797,-.14-.25*j),(1.224,.011,.048),teal)
    box((1.37,.795,-1.73),(.94,.26,.52),white,.11)
    box((-1.58,1.32,-1.66),(1.72,2.67,.7),walnut,.094)
    for j in [-1,1]:
        box((-1.58+.41*j,1.3,-1.285),(.79,2.42,.07),wood,.045)
        box((-1.58+.128*j,1.3,-1.214),(.048,.39,.09),gold,.02)
    box((-1.09,1.67,-1.243),(.49,1.52,.048),ice,.045)
    for j in range(3):box((-1.09,1.84-j*.093,-1.213),(.34,.034,.02),white,.004,.29,'Z')
    for j in range(2):
        x=-1.88+.37*j
        box((x,1.65,-1.118),(.34,.55,.066),[sky,teal][j],.07)
        for s in [-1,1]: box((x+s*.15,1.82,-1.09),(.16,.248,.066),[sky,teal][j],.03,s*.42,'Z')
        for i in range(4): oval((x,1.8-i*.09,-1.072),(.013,.014,.01),white)
    desk(-1.25,-.06,.794)
    rod((-1.11,1.154,-.11),(-1.11,1.154,.061),.195,red,n=24)
    rod((-1.11,1.154,.065),(-1.11,1.154,.075),.158,cream,n=24)
    for j in range(12):
        a=pi*j/6
        oval((-1.11+.13*cos(a),1.154+.13*sin(a),.085),(.011,.011,.01),ink)
    line([(-1.17,1.23,.09),(-1.11,1.154,.09),(-1.025,1.154,.09)],.014,ink)
    for s in [-1,1]:
        oval((-1.11+s*.125,1.352,.02),(.107,.064,.063),gold,14,-s*.55)
        box((-1.11+s*.094,.95,.04),(.044,.114,.045),ink,.016,s*.31,'Z')
    box((1.216,1.102,-.82),(.432,.643,.321),ink,.1)
    box((1.216,1.032,-.655),(.366,.291,.13),sky,.057)
    box((1.216,1.086,-.584),(.321,.026,.023),orange)
    export("environments/home/bedroom")
def kitchen(work):
    shell(work)
    for x in (-1.53,1.53):
        box((x,.532,-.871),(1.541,1.052,.98),sea if work else wood,.05)
        box((x,1.084,-.871),(1.573,.09,1.04),cream,.048)
        for j in range(3):
            box((x,.283+.281*j,-.357),(1.38,.246,.078),teal if work else orange,.038)
            box((x,.312+.281*j,-.299),(.36,.036,.046),steel,.019)
        for i in range(5):
            box((x,1.202+.171*i,-1.65),(1.55,.161,.04),ice if i%2 else white)
    box((-1.241,1.414,-.918),(.622,.562,.513),ink,.072)
    box((-1.241,1.437,-.647),(.49,.39,.05),steel,.014)
    for s in [-1,1]:
        oval((-1.241+s*.13,1.57,-.611),(.034,.034,.021),red if s<0 else gold)
        rod((-1.241+s*.12,1.364,-.522),(-1.241+s*.12,1.488,-.522),.036,ink)
        mug(-1.241+s*.12,1.129,-.52,white)
    for i in range(4):
        rod((1.313,1.135+i*.13,-.63),(1.313,1.252+i*.13,-.63),.175,steel)
        rod((1.313,1.238+i*.13,-.63),(1.313,1.256+i*.13,-.63),.179,sea)
    for j in range(3):
        rod((.987,1.135+j*.029,-.672),(.987,1.157+j*.029,-.672),.173,white)
        oval((.93+j*.069,1.228,-.658),(.06,.048,.074),gold)
    planter(1.694,1.139,-1,.82)
    if work:chair(-1.374,.34)
    export("environments/office/cafe" if work else "environments/home/kitchen")
def studio():
    shell(True)
    box((0,2.11,-1.922),(2.704,1.55,.103),ink,.05)
    box((0,2.11,-1.859),(2.565,1.41,.062),white,.03)
    for i in range(8):
        box((-.98+i*.27,2.05,-1.812),(.176,.23+i*.084,.04),[sea,orange,gold][i%3])
    for x in [-1.53,1.53]:
        desk(x,-1,1.47)
        chair(x,-.07)
        computer(x,-1.11,.917)
    export("environments/office/studio")
def costumes():
    global role,style_colors
    source=src.read_text(encoding="utf8").split("def commuter(style):")[1].split("    export('characters/")[0]
    source=source.replace("    hero=style==0","    shirt,pants,skin,hair=style_colors.split()\n    hero=False")
    source=source.replace("    if style==1:",'''
    if role in ["mira","baba","nila"]:
        rod((-.035,1.618,.264),(.035,1.618,.264),.009,ink)
        for u in [-1,1]:
            line([(u*.104+.088*cos(i*pi/9),1.62+.09*sin(i*pi/9),.26) for i in range(19)],.009,ink)
    if role in ["baba","salim","pandu"]:
        for u in [-1,1]:oval((u*.041,1.536,.244),(.055,.014,.017),hair,12,-u*.24)
    if role in ["asha","mira","nila","tara"]:
        oval((0,1.737,.224),(.016,.017,.009),red,10)
        for u in [-1,1]:oval((u*.248,1.5,.036),(.025,.041,.021),gold)
        if role in ["asha","tara"]:
            for u in [-1,1]:oval((u*.177,1.459,-.149),(.111,.21,.101),hair)
            joint="spine"
            box((0,1.157,.151),(.145,.568,.029),pants,.021,-.683,'Z')
            box((.046,1.117,.169),(.019,.566,.015),gold,.006,-.683,'Z')
            joint="head"
    if role in ["pandu","sagar","rita"]:
        oval((0,1.934,0),(.302,.124,.284),shirt)
        box((0,1.875,.214),(.537,.045,.268),pants,.027)
    if style==1:''')
    exec("def costume(style):"+source+'    export("characters/story/"+role)',globals())
    for role,style_colors in zip("asha baba mira nila sagar tara pandu salim rita".split(),[
        "bd2762 20866b bc643b 382130","ece3be 453050 a15538 695564","582f86 252153 d88451 241828",
        "2fa6b6 22407a 904128 391f32","dc4937 17395e d68056 452928","fc9c22 bd2b49 96442d 211629",
        "fff3cd a63225 b55d38 251934","b48753 533a33 b5663d 3d2d32","303e72 d7a130 c8704a 24152a"]):
        costume(int(role in ["asha","mira","nila","tara"]))
bedroom()
kitchen(False)
kitchen(True)
studio()
costumes()
