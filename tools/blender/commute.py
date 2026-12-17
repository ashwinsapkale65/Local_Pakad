# Cross-street fleet and commuter accessories
for typ,col in [('taxi',black),('car','16a7bd'),('van','ffeed7'),('tempo','156baf')]:
    truck=typ in ('van','tempo')
    box((0,.643,0),(1.84,.704,4.244),col,.21)
    box((0,.356,0),(1.83,.16,4.24),ink,.07)
    for s in [-1,1]:
        for z in [-1.36,1.36]: wheel(s*.827,.36,z,.357,.127)
        box((0,.541,s*2.126),(1.701,.121,.08),steel,.031)
        box((s*.651,.784,2.097),(.433,.155,.085),white,.05)
        box((s*.651,.784,-2.097),(.395,.171,.087),red,.05)
    end=1.45 if truck else 0
    loft((0,.92,end),[(0,.873,.706 if truck else 1.632),(.615,.768,.565 if truck else 1.188)],glass,16,square=.123)
    box((0,1.595,end),(1.604,.146,1.227 if truck else 2.447),gold if typ=='taxi' else col,.119)
    if truck:
        box((0,1.302,-.71),(1.857,1.577,2.647),cream if typ=='tempo' else white,.078)
        for s in [-1,1]:
            box((s*.935,1.399,-.71),(.045,.514,2.64),orange if typ=='van' else col)
            for k in range(4): box((s*.968,1.4,k*.46-1.363),(.022,.351,.191),white,0,.36)
    else:
        for s in [-1,1]:
            rod((s*.867,.955,0),(s*.762,1.548,0),.058,col)
            box((s*.908,1.147,.953),(.29,.151,.211),col,.061)
    if typ=='taxi': box((0,1.723,0),(.496,.161,.281),gold,.042)
    export('vehicles/'+typ)

rod((.25,.894,0),(.25,2.192,0),.019,ink)
loft((.25,2.032,0),[(0,.695,.695),(.161,.521,.521),(.237,.135,.135),(.256,.043,.043)],'fd4367',16,soft=False)
oval((.25,2.302,0),(.036,.068,.036),gold)
export('props/umbrella')
loft((0,0,0),[(.699,.31,.212),(1.25,.282,.184),(1.353,.215,.158),(1.387,.141,.126)],gold,16)
box((0,1.012,.201),(.018,.546,.022),orange)
export('props/coat')
box((0,1.113,-.266),(.543,.54,.327),orange,.064)
box((0,1.26,-.43),(.519,.102,.03),white,.016)
export('props/courier')
for i in range(3):
    rod((.31,.421+i*.114,0),(.31,.527+i*.114,0),.119,steel,n=12)
    rod((.31,.511+i*.114,0),(.31,.529+i*.114,0),.123,white,n=12)
export('props/dabba')
rod((0,1.884,0),(0,2.074,0),.264,ink,.241,18)
oval((0,1.902,.196),(.249,.027,.164),ink)
box((0,1.967,.25),(.094,.079,.023),gold,.021)
export('props/cap')
for s in [-1,1]:
    rod((s*.101,1.617,.241),(s*.101,1.617,.265),.085,ink,n=14)
rod((-.061,1.62,.247),(.061,1.62,.247),.011,ink)
export('props/shades')
# Spin accents on the outer hubs
rod((-.03,0,0),(.03,0,0),.23,steel,n=16)
for t in range(3): box((0,0,0),(.076,.424,.051),ink,0,t*pi/3)
export('trains/hub')
