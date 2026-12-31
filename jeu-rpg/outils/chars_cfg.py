CAU=dict(african=0.,asian=0.,caucasian=1.); AFR=dict(african=.9,asian=0.,caucasian=.1); MIX=dict(african=.2,asian=.4,caucasian=.4)
T0=dict(body=6500,cloth=3600,hair=2500,eyes=200,brows=120,lash=120)
TN=dict(body=5000,cloth=2600,hair=1800,eyes=160,brows=80,lash=80)
TE=dict(body=4200,cloth=2400,hair=1200,eyes=120,brows=60,lash=60)
def m(g,a,mu,w,h,p=.5,r=CAU): return dict(gender=float(g),age=a,muscle=mu,weight=w,height=h,proportions=p,race=r)
R='donitz_monk_robe'; RD=R+'_hood_down'; RH=R+'_hood'; RO=R+'_hood_off'
VP='rehmanpolanski_viking_pants'; VB='rehmanpolanski_viking_boots'; VT='rehmanpolanski_viking_tunic'
def C(n,**k): return dict(n=n,**k)
def t(r,g,b,**k): return dict(tint=(r,g,b),**k)
CH={
 'hero_m':dict(macro=m(1,.56,.7,.45,.62,.8),skin='jartur69_middleage_slavic_male_with_genitals_and_beard',tris=T0,hair='short02',hairopt=dict(col=dict(bri=.7)),eye='blue',
   clothes=[C(VB,cut=.22,col=dict(bri=.75)),C(R,col=t(.06,.11,.25))]),
 'hero_f':dict(macro=m(0,.5,.6,.42,.55,.85),skin='toigo_light_skin_female_freckles',tris=T0,hair='braid01',hairopt=dict(col=t(.20,.075,.035,mx=1.5,gam=.6)),eye='green',
   clothes=[C('grinsegold_female_pirate_boots',cut=.2,col=dict(bri=.7)),C(R,col=t(.26,.05,.07))]),
 'elder':dict(macro=m(1,.93,.4,.35,.66),skin='jartur69_old_slavic_male_with_genitals_and_beard',tris=TN,haircap=1.0,hair='o4saken_long01',hairopt=dict(col=t(.62,.62,.63)),browsopt=dict(col=t(.7,.7,.7)),eye='ice',
   clothes=[C(VB,cut=.22),C(R,col=t(.10,.17,.13)),C('maciekg_wizard_hat',src='Fabric030',uv=3,col=t(.09,.15,.115))],beard=dict(len=.34,hair='o4saken_long01',u=(.3,.42),v=(.9,.1),col=t(.72,.72,.73))),
 'smith':dict(macro=m(1,.68,.98,.7,.7,.6),skin='rehmanpolanski_skin_viking_tattoos',tris=TN,hair='short01',hairopt=dict(col=t(.10,.06,.04)),eye='brown',
   clothes=[C(VP,col=t(.16,.11,.07)),C(VB,col=dict(bri=.6))],beard=dict(short=1,len=.075,mus=.045,hair='o4saken_long01',u=(.3,.42),v=(.9,.3),col=t(.12,.07,.045))),
 'healer':dict(macro=m(0,.6,.45,.5,.5,.7,MIX),skin='onlytheghosts_young_eurasian_female',tris=TN,hair='rehmanpolanski_hair_bun_brown',eye='brownlight',
   clothes=[C('toigo_flats',col=t(.12,.08,.05)),C('elvs_goddess_dress7',col=t(.32,.42,.30))]),
 'inn':dict(macro=m(0,.7,.4,.72,.45,.5),skin='middleage_caucasian_female',tris=TN,hair='elvs_reverse_french_braid_bun',hairopt=dict(col=t(.16,.09,.045,mx=1.4,gam=.5)),eye='brown',
   clothes=[C('toigo_flats',col=t(.12,.08,.05)),C('wdg_mycenaean_tunic',col=t(.36,.20,.12)),]),
 'peasant_m':dict(macro=m(1,.62,.55,.5,.5,.5),skin='middleage_caucasian_male',tris=TN,hair='short04',hairopt=dict(col=t(.16,.10,.06)),eye='brown',
   clothes=[C('toigo_wool_pants',col=t(.17,.13,.09)),C('toigo_ankle_boots_male',col=dict(bri=.8)),C('toigo_fisherman_sweater',col=t(.42,.36,.26))]),
 'peasant_f':dict(macro=m(0,.45,.4,.45,.45,.6),skin='toigo_light_skin_female_ginger',tris=TN,hair='elvs_french_braid_variation',hairopt=dict(col=t(.30,.13,.05,mx=1.4,gam=.5)),eye='green',
   clothes=[C('toigo_flats',col=t(.15,.1,.06)),C('elvs_goddess_dress1',col=t(.40,.33,.24))]),
 'merchant':dict(macro=m(1,.72,.45,.85,.42,.5,AFR),skin='middleage_african_male',tris=TN,hair='afro01',eye='brown',
   clothes=[C(VB,cut=.22),C(R,col=t(.30,.20,.05))]),
 'guard':dict(macro=m(1,.55,.8,.5,.72,.7),skin='middleage_caucasian_male',tris=TN,eye='grey',
   clothes=[C(VP,col=t(.12,.10,.09)),C(VB),C(VT,metal=.35,rough=.55),C('javherre_casco_caballero_templario_templar_knight_helmet',metal=.8,rough=.4)]),
 'cultist':dict(macro=m(1,.6,.5,.4,.6),skin='bobby_03_grey_skinned_person',tris=TE,tex=512,eye='ice',
   clothes=[C(VB,cut=.22,col=dict(bri=.4)),C(R,col=t(.10,.02,.025)),C(RH,col=t(.08,.015,.02))]),
 'ghoul':dict(macro=m(1,.7,.55,.18,.5,.3),skin='naim_abbassi_zombie_skin',skinopt=dict(bri=.5,sat=.75),tris=TE,eye='ice',
   clothes=[C('toigo_wool_pants',col=t(.09,.08,.07))]),
 'ghoul_f':dict(macro=m(0,.7,.4,.15,.45,.4),skin='sohh_female_zombie_skin',tris=TE,hair='o4saken_long01',hairopt=dict(col=t(.07,.07,.06)),eye='ice',
   clothes=[C('wdg_mycenaean_tunic',col=t(.15,.14,.12))]),
 'brute':dict(macro=m(1,.6,1.,.85,1.,.3),skin='sonntag78_orkifyheadtarget_custom_skin',tris=TE,eye='brownlight',
   clothes=[C(VP,col=t(.12,.08,.05)),C(VB,col=dict(bri=.5)),C('maciekg_leather_helmet',col=dict(bri=.6))]),
 'boss':dict(macro=m(1,.85,.8,.35,1.,.6),skin='reizibarrientos_white_walker_skin',tris=T0,eye='ice',
   clothes=[C(VB,cut=.226,col=dict(bri=.3)),C(R,col=t(.045,.035,.07)),C('culturalibre_warrior_helmet_02',metal=.7,rough=.4)]),
}
import os
A='/root/w/acg/'
for c in CH.values():
    for q in c['clothes']:
        if isinstance(q.get('src'),str): q['src']=(A+q['src']+'_Color.jpg',A+q['src']+'_NormalGL.jpg')
