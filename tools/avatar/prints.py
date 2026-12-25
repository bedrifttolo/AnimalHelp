"""Prints for the clothes and paint for the face, drawn once and coloured in the game.
In a print red is the second colour, green white and blue ink; black is no print at all. Pictures in their own colours
are called x_*. python3 tools/avatar/prints.py"""
import math,random,sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
OUT=Path('client/art/avatar/print');S=1024;D=256
R,G,B,N=(255,0,0),(0,255,0),(0,0,255),(0,0,0)
FONT='client/fonts';pi=math.pi
class Pen:
 """Draws in a frame of its own: 0,0 is the middle and 1 the edge."""
 def __init__(s,d,x,y,r,a=0.,tint=None):s.d,s.x,s.y,s.r,s.a,s.t=d,x,y,r,a,tint
 def p(s,x,y):c,q=math.cos(s.a),math.sin(s.a);return s.x+(x*c-y*q)*s.r,s.y+(x*q+y*c)*s.r
 def c(s,c):return s.t(c) if s.t else c
 def poly(s,pts,c):s.d.polygon([s.p(*q) for q in pts],fill=s.c(c))
 def e(s,x,y,rx,ry=None,c=R,a=0.,a0=0,a1=2*pi):
  ry=rx if ry is None else ry;n=40;s.poly([(x+rx*math.cos(t)*math.cos(a)-ry*math.sin(t)*math.sin(a),y+rx*math.cos(t)*math.sin(a)+ry*math.sin(t)*math.cos(a)) for t in [a0+(a1-a0)*i/n for i in range(n+1)]],c)
 def line(s,pts,w,c):
  q=[s.p(*k) for k in pts];w=max(1,w*s.r);s.d.line(q,fill=s.c(c),width=int(w),joint='curve')
  for x,y in(q[0],q[-1]):s.d.ellipse([x-w/2,y-w/2,x+w/2,y+w/2],fill=s.c(c))
 def arc(s,x,y,r,a0,a1,w,c,ry=None):s.line([(x+r*math.cos(a0+(a1-a0)*i/24),y+(ry or r)*math.sin(a0+(a1-a0)*i/24)) for i in range(25)],w,c)
 def star(s,x,y,r,c=R,n=5,k=.45,a=0.):s.poly([(x+(r if i%2==0 else r*k)*math.sin(a+pi*i/n),y-(r if i%2==0 else r*k)*math.cos(a+pi*i/n)) for i in range(2*n)],c)
 def heart(s,x,y,r,c=R):s.poly([(x+r*1.05*math.sin(t)**3,y-r*(.82*math.cos(t)-.32*math.cos(2*t)-.13*math.cos(3*t)-.06*math.cos(4*t))) for t in [2*pi*i/60 for i in range(61)]],c)
 def petal(s,x,y,r,n,c,w=.45,a=0.):
  for i in range(n):t=a+2*pi*i/n;s.e(x+math.cos(t)*r*.55,y+math.sin(t)*r*.55,r*.5,r*w,c,t)
M={}
def motif(f):M[f.__name__]=f;return f
def eyes(p,x=.3,y=-.05,r=.1,c=B):p.e(-x,y,r,r*1.2,c);p.e(x,y,r,r*1.2,c);p.e(-x+r*.3,y-r*.4,r*.35,c=G);p.e(x+r*.3,y-r*.4,r*.35,c=G)
def snout(p,y=.25,r=.09,c=B,m=True):
 p.poly([(-r,y-r*.6),(r,y-r*.6),(0,y+r*.7)],c)
 if m:p.arc(-.13,y+.10,.13,0,pi*.95,.05,c);p.arc(.13,y+.10,.13,.05*pi,pi,.05,c)
@motif
def paw(p):
 p.e(0,.30,.52,.42,R)
 for x,y,a in((-.66,-.12,-.3),(-.25,-.52,-.1),(.25,-.52,.1),(.66,-.12,.3)):p.e(x,y,.19,.26,R,a)
@motif
def heart(p):p.heart(0,-.02,.92,R);p.e(-.42,-.36,.16,.10,G,-.6)
@motif
def star(p):p.star(0,.06,1.,R)
@motif
def bone(p):
 for q in(-1,1):p.e(q*.62,-.22,.28,c=G);p.e(q*.62,.22,.28,c=G)
 p.poly([(-.62,-.2),(.62,-.2),(.62,.2),(-.62,.2)],G)
@motif
def cat(p):
 for q in(-1,1):p.poly([(q*.78,-.95),(q*.80,-.02),(q*.12,-.56)],R);p.poly([(q*.68,-.68),(q*.68,-.20),(q*.34,-.48)],G)
 p.e(0,.10,.82,.70,R);eyes(p,.34,.02,.11);p.e(0,.36,.30,.22,G);snout(p,.26,.09)
 for q in(-1,1):
  for a in(-.1,.12):p.line([(q*.45,.34+a*.6),(q*.95,.28+a*2)],.035,B)
@motif
def dog(p):
 p.e(0,.05,.72,.78,G)
 for q in(-1,1):p.e(q*.74,-.06,.24,.56,R,q*-.25)
 p.e(.30,-.10,.26,.32,R);eyes(p,.28,-.08,.10);p.e(0,.28,.16,.11,B);p.line([(0,.36),(0,.5)],.05,B);p.arc(-.15,.46,.15,0,pi*.95,.05,B);p.arc(.15,.46,.15,.05*pi,pi,.05,B)
@motif
def bunny(p):
 for q in(-1,1):p.e(q*.30,-.56,.18,.46,G,q*.12);p.e(q*.30,-.54,.09,.34,R,q*.12)
 p.e(0,.30,.66,.58,G);eyes(p,.28,.20,.09);p.e(-.44,.44,.13,.08,R);p.e(.44,.44,.13,.08,R);snout(p,.42,.07)
@motif
def fox(p):
 for q in(-1,1):p.poly([(q*.86,-.92),(q*.88,.10),(q*.12,-.46)],R);p.poly([(q*.74,-.62),(q*.74,-.14),(q*.40,-.42)],B)
 p.poly([(-.92,-.02),(-.5,-.52),(.5,-.52),(.92,-.02),(.42,.56),(0,.92),(-.42,.56)],R)
 for q in(-1,1):p.poly([(q*.92,-.02),(q*.44,.12),(0,.62),(0,.92),(q*.42,.56)],G)
 eyes(p,.36,.0,.09);p.e(0,.80,.13,.10,B)
@motif
def bear(p):
 for q in(-1,1):p.e(q*.58,-.56,.28,c=R);p.e(q*.58,-.56,.15,c=G)
 p.e(0,.08,.82,.76,R);eyes(p,.32,-.06,.09);p.e(0,.34,.36,.28,G);snout(p,.26,.10)
@motif
def panda(p):
 for q in(-1,1):p.e(q*.60,-.58,.28,c=B)
 p.e(0,.08,.84,.78,G)
 for q in(-1,1):p.e(q*.33,-.0,.22,.27,B,q*.5);p.e(q*.31,-.02,.08,c=G)
 snout(p,.32,.10)
@motif
def frog(p):
 for q in(-1,1):p.e(q*.48,-.50,.32,c=R);p.e(q*.48,-.52,.21,c=G);p.e(q*.48,-.50,.11,c=B)
 p.e(0,.18,.90,.66,R);p.arc(0,.12,.52,.15*pi,.85*pi,.07,B);p.e(-.55,.28,.13,.08,G);p.e(.55,.28,.13,.08,G)
@motif
def owl(p):
 p.poly([(-.72,-.95),(-.2,-.62),(.2,-.62),(.72,-.95),(.76,.1),(-.76,.1)],R);p.e(0,.10,.78,.84,R);p.e(0,.45,.46,.44,G)
 for q in(-1,1):p.e(q*.34,-.24,.32,c=G);p.e(q*.32,-.22,.16,c=B);p.e(q*.36,-.28,.05,c=G)
 p.poly([(-.10,-.06),(.10,-.06),(0,.16)],B)
 for y in(.34,.54,.72):
  for x in(-.2,0,.2):p.arc(x,y,.08,0,pi,.035,R)
@motif
def penguin(p):p.e(0,0,.70,.94,B);p.e(0,.18,.50,.68,G);p.e(-.22,-.32,.26,.28,G);p.e(.22,-.32,.26,.28,G);eyes(p,.18,-.34,.08);p.poly([(-.13,-.20),(.13,-.20),(0,.02)],R);p.e(-.28,.92,.24,.10,R);p.e(.28,.92,.24,.10,R)
@motif
def hedgehog(p):
 for i in range(15):a=pi*(.86+i*.075);p.poly([(.05+.62*math.cos(a-.14),.12+.55*math.sin(a-.14)),(.05+1.0*math.cos(a),.12+.92*math.sin(a)),(.05+.62*math.cos(a+.14),.12+.55*math.sin(a+.14))],R)
 p.e(.05,.14,.74,.58,R);p.e(-.45,.32,.42,.34,G);p.e(-.86,.32,.10,c=B);p.e(-.50,.18,.08,c=B);p.e(-.3,.70,.14,.08,B);p.e(.35,.70,.14,.08,B)
@motif
def turtle(p):
 p.e(.86,-.10,.24,.20,G);p.e(.92,-.14,.05,c=B)
 for x in(-.45,.40):p.e(x,.50,.18,.20,G)
 p.e(0,.30,.78,.80,R,0,pi,2*pi);p.poly([(-.82,.28),(.82,.28),(.78,.42),(-.78,.42)],G)
 for x,y in((-.35,-.02),(.32,-.02),(0,-.24)):p.star(x,y,.17,G,6,.86)
@motif
def fish(p):p.poly([(.45,0),(1,-.46),(.86,0),(1,.46)],R);p.e(-.15,0,.74,.48,R);p.e(-.52,-.10,.10,c=G);p.e(-.54,-.10,.05,c=B);[p.arc(x,0,.26,-.5*pi,.5*pi,.05,G) for x in(-.30,-.05,.2)]
@motif
def bird(p):p.e(.02,.10,.62,.52,R);p.e(-.42,-.30,.36,c=R);p.poly([(-.74,-.36),(-1,-.22),(-.72,-.14)],B);p.e(-.48,-.36,.07,c=B);p.poly([(.5,.0),(1,-.28),(.92,.30)],R);p.e(.12,.06,.38,.24,G,.3);p.line([(-.05,.58),(-.05,.86)],.05,B);p.line([(.18,.58),(.18,.86)],.05,B)
@motif
def mouse(p):
 for q in(-1,1):p.e(q*.60,-.45,.40,c=R);p.e(q*.60,-.45,.24,c=G)
 p.e(0,.20,.68,.66,R);eyes(p,.26,.10,.10);p.e(0,.46,.12,.09,B)
@motif
def horse(p):
 p.poly([(.02,-.74),(.52,-.62),(.86,-.12),(.92,.62),(.80,.96),(.30,.96),(.40,.20)],G);p.poly([(-.12,-.98),(.14,-.72),(.44,-.42),(.62,.16),(.66,.96),(-.34,.96),(-.24,.46),(-.10,.20),(-.40,.30),(-.62,.52),(-.86,.44),(-.94,.18),(-.70,-.14),(-.42,-.50),(-.20,-.66)],R)
 p.poly([(-.10,-.92),(.02,-.68),(-.14,-.62)],G);p.e(-.30,-.26,.075,c=B);p.e(-.78,.22,.045,c=B);p.line([(-.80,.38),(-.60,.34)],.04,B)
@motif
def unicorn(p):M['horse'](p);p.poly([(-.34,-.56),(-.66,-1.12),(-.14,-.70)],G)
@motif
def dino(p):
 p.poly([(-1,.62),(-.55,.30),(-.3,-.05),(.10,-.30),(.12,-.70),(.35,-.95),(.75,-.92),(.95,-.66),(.90,-.45),(.52,-.40),(.50,.05),(.42,.50),(.40,.92),(.16,.92),(.10,.62),(-.12,.62),(-.14,.92),(-.38,.92),(-.45,.60)],R)
 for x,y in((-.62,.16),(-.40,-.12),(-.12,-.32),(.02,-.62)):p.poly([(x-.12,y+.14),(x-.02,y-.18),(x+.14,y+.04)],G)
 p.e(.56,-.72,.07,c=B)
@motif
def snake(p):p.line([(-.8,.7),(-.2,.8),(.5,.62),(.55,.30),(.0,.16),(-.55,.0),(-.55,-.36),(-.05,-.48),(.42,-.58)],.30,R);p.e(.55,-.62,.24,.19,R);p.e(.60,-.68,.06,c=B);p.line([(.76,-.60),(.98,-.56)],.05,B);[p.e(x,y,.08,c=G) for x,y in((-.2,.78),(.35,.40),(-.5,-.2),(.0,-.48))]
@motif
def butterfly(p):
 for q in(-1,1):p.e(q*.46,-.30,.50,.42,R,q*-.5);p.e(q*.38,.38,.36,.32,R,q*.5);p.e(q*.50,-.32,.22,.18,G,q*-.5);p.e(q*.40,.40,.14,.12,G);p.line([(0,-.4),(q*.22,-.82)],.045,B)
 p.e(0,.02,.09,.56,B)
@motif
def bee(p):
 for q in(-1,1):p.e(q*.32,-.44,.30,.40,G,q*.5)
 p.e(0,.16,.72,.50,R)
 for x in(-.28,.06,.40):p.poly([(x-.08,-.30+abs(x)*.12),(x+.08,-.30+abs(x)*.14),(x+.08,.62-abs(x)*.14),(x-.08,.62-abs(x)*.12)],B)
 p.e(-.52,.08,.07,c=B)
@motif
def ladybird(p):p.e(0,.10,.76,.80,R);p.e(0,-.62,.40,.28,B);p.line([(0,-.55),(0,.88)],.06,B);[p.e(x,y,.13,c=B) for x,y in((-.36,-.10),(.36,-.10),(-.32,.38),(.32,.38))]
@motif
def flower(p):p.petal(0,0,.92,6,R);p.e(0,0,.26,c=G)
@motif
def daisy(p):p.petal(0,0,.95,10,G,.26);p.e(0,0,.28,c=R)
@motif
def tulip(p):p.line([(0,0),(0,.95)],.08,B);p.e(-.30,.55,.12,.34,B,-.6);p.e(.30,.55,.12,.34,B,.6);p.poly([(-.46,-.75),(-.22,-.40),(0,-.88),(.22,-.40),(.46,-.75),(.46,-.05),(.2,.18),(-.2,.18),(-.46,-.05)],R)
@motif
def sunflower(p):p.petal(0,0,.98,14,R,.20);p.e(0,0,.40,c=B);[p.e(.24*math.cos(a),.24*math.sin(a),.035,c=G) for a in [2*pi*i/8 for i in range(8)]]
@motif
def leaf(p):p.poly([(0,-.98),(.46,-.40),(.52,.12),(.24,.52),(0,.66),(-.24,.52),(-.52,.12),(-.46,-.40)],R);p.line([(0,-.7),(0,.98)],.06,G);[p.line([(0,y),(q*.32,y-.24)],.045,G) for y in(-.2,.12,.42) for q in(-1,1)]
@motif
def palm(p):
 for i in range(7):a=-pi*.5+(i-3)*.42;p.e(.50*math.cos(a),.35+.62*math.sin(a),.62,.11,R,a)
@motif
def mushroom(p):p.poly([(-.24,.05),(.24,.05),(.32,.80),(.18,.94),(-.18,.94),(-.32,.80)],G);p.e(0,.10,.88,.92,R,0,pi,2*pi);[p.e(x,y,r,c=G) for x,y,r in((-.42,-.20,.15),(.10,-.48,.18),(.48,-.14,.13))]
@motif
def cactus(p):p.line([(0,-.70),(0,.55)],.42,R);p.line([(-.55,-.12),(-.55,.18),(0,.22)],.22,R);p.line([(.55,-.34),(.55,-.02),(0,.02)],.22,R);p.poly([(-.40,.52),(.40,.52),(.30,.96),(-.30,.96)],G);p.petal(0,-.92,.18,5,G)
@motif
def tree(p):p.poly([(-.10,.6),(.10,.6),(.10,.98),(-.10,.98)],B);[p.poly([(0,y-.52),(w,y+.12),(-w,y+.12)],R) for y,w in((.48,.72),(.10,.58),(-.32,.42))];p.star(0,-.88,.14,G)
@motif
def strawberry(p):p.poly([(-.66,-.38),(-.30,-.56),(.30,-.56),(.66,-.38),(.56,.22),(.0,.95),(-.56,.22)],R);[p.e(x,y,.045,.07,G) for x,y in((-.34,-.16),(0,-.22),(.34,-.16),(-.2,.14),(.2,.14),(0,.44))];p.star(0,-.60,.42,B,6,.42)
@motif
def cherry(p):p.line([(-.40,.30),(.10,-.85),(.44,.42)],.06,B);p.e(-.42,.46,.36,c=R);p.e(.46,.56,.34,c=R);p.e(-.54,.34,.09,c=G);p.e(.34,.44,.09,c=G);p.e(.36,-.76,.30,.13,B,-.3)
@motif
def lemon(p):p.e(0,0,.74,.54,R,-.5);p.e(.70,-.38,.16,c=R);p.e(-.70,.38,.14,c=R);p.e(-.18,-.24,.20,.08,G,-.5)
@motif
def melon(p):p.e(0,-.36,.98,1.1,B,0,0,pi);p.e(0,-.36,.86,.96,G,0,0,pi);p.e(0,-.36,.78,.87,R,0,0,pi);[p.e(x,y,.05,.08,B) for x,y in((-.4,-.12),(0,-.12),(.4,-.12),(-.2,.16),(.2,.16))]
@motif
def avocado(p):p.poly([(.58*math.sin(t)*(1-.28*math.cos(t)),.12-.86*math.cos(t)) for t in [2*pi*i/40 for i in range(41)]],B);p.poly([(.48*math.sin(t)*(1-.28*math.cos(t)),.12-.74*math.cos(t)) for t in [2*pi*i/40 for i in range(41)]],G);p.e(0,.34,.26,c=R)
@motif
def donut(p):p.e(0,0,.90,c=R);[p.line([(x,y),(x+.10*math.cos(a),y+.10*math.sin(a))],.07,G if i%2 else B) for i,(x,y,a) in enumerate([(.62*math.cos(t),.62*math.sin(t),t*2.3) for t in [2*pi*i/11 for i in range(11)]])];p.e(0,0,.32,c=N)
@motif
def icecream(p):p.poly([(-.44,.06),(.44,.06),(0,.98)],G);p.line([(-.25,.12),(.14,.62)],.04,B);p.line([(.25,.12),(-.14,.62)],.04,B);p.e(0,-.28,.56,c=R);p.e(-.36,.06,.16,c=R);p.e(.0,.10,.16,c=R);p.e(.36,.06,.16,c=R);p.e(-.18,-.50,.12,.07,G,-.5)
@motif
def pizza(p):p.poly([(-.78,-.62),(.78,-.62),(0,.98)],G);p.line([(-.78,-.70),(.78,-.70)],.24,R);[p.e(x,y,.16,c=R) for x,y in((-.28,-.28),(.28,-.20),(.0,.24))]
@motif
def cupcake(p):p.poly([(-.52,.16),(.52,.16),(.38,.92),(-.38,.92)],G);[p.line([(x,.2),(x*.75,.9)],.04,B) for x in(-.26,0,.26)];p.e(0,.02,.66,.28,R);p.e(0,-.26,.48,.24,R);p.e(0,-.50,.28,.18,R);p.e(0,-.76,.13,c=B)
@motif
def snowflake(p):
 for i in range(6):
  a=pi*i/3;u=lambda r,o=0:(r*math.cos(a)-o*math.sin(a),r*math.sin(a)+o*math.cos(a));p.line([(0,0),u(.95)],.09,G)
  for r in(.42,.68):p.line([u(r),u(r+.20,.20)],.07,G);p.line([u(r),u(r+.20,-.20)],.07,G)
@motif
def moon(p):
 a=[(-.10+.88*math.cos(k),.88*math.sin(k)) for k in [.26*pi+1.48*pi*i/40 for i in range(41)]];b=[(.22+.66*math.cos(k),.70*math.sin(k)) for k in [1.70*pi-1.40*pi*i/40 for i in range(41)]];p.poly(a+b,R);p.star(.46,-.06,.32,G);p.star(.74,.50,.15,G)
@motif
def sun(p):[p.poly([(.62*math.cos(a-.17),.62*math.sin(a-.17)),(1.0*math.cos(a),1.0*math.sin(a)),(.62*math.cos(a+.17),.62*math.sin(a+.17))],R) for a in [2*pi*i/12 for i in range(12)]];p.e(0,0,.56,c=R);eyes(p,.20,-.06,.06);p.arc(0,.08,.20,.1*pi,.9*pi,.05,B)
@motif
def cloud(p):[p.e(x,y,r,c=G) for x,y,r in((-.48,.16,.36),(0,-.10,.48),(.46,.12,.38))];p.poly([(-.5,.1),(.5,.1),(.5,.50),(-.5,.52)],G)
@motif
def bolt(p):p.poly([(.18,-1),(-.55,.10),(-.05,.10),(-.20,1),(.56,-.18),(.05,-.18)],R)
@motif
def drop(p):p.poly([(.62*math.sin(t)*(1-math.cos(t))*.62,.12+.86*-math.cos(t)*-1*-1) for t in [2*pi*i/40 for i in range(41)]],R);p.e(-.2,.4,.12,.2,G)
@motif
def planet(p):p.e(0,0,.62,c=R);p.e(-.2,-.24,.14,c=G);p.e(.22,.2,.1,c=G);p.arc(0,0,1.0,-.10*pi,1.10*pi,.10,G,.34)
@motif
def rocket(p):p.poly([(-.30,.45),(-.66,.80),(-.28,.80)],R);p.poly([(.30,.45),(.66,.80),(.28,.80)],R);p.poly([(0,-1),(.34,-.42),(.34,.62),(-.34,.62),(-.34,-.42)],G);p.poly([(0,-1),(.31,-.48),(-.31,-.48)],R);p.e(0,-.10,.18,c=B);p.poly([(-.2,.66),(.2,.66),(0,1.05)],R)
@motif
def crown(p):p.poly([(-.86,.58),(-.92,-.42),(-.44,.02),(0,-.72),(.44,.02),(.92,-.42),(.86,.58)],R);[p.e(x,y,.12,c=G) for x,y in((-.92,-.48),(0,-.80),(.92,-.48),(-.4,.34),(0,.30),(.4,.34))]
@motif
def anchor(p):p.arc(0,-.70,.18,0,2*pi,.10,R);p.line([(0,-.5),(0,.82)],.14,R);p.line([(-.36,-.24),(.36,-.24)],.12,R);p.arc(0,.18,.68,.08*pi,.92*pi,.14,R)
@motif
def mountain(p):p.poly([(-1,.72),(-.30,-.55),(.40,.72)],R);p.poly([(-.12,.72),(.48,-.20),(1,.72)],R);p.poly([(-.30,-.55),(-.08,-.14),(-.24,-.22),(-.36,-.06),(-.52,-.14)],G);p.poly([(.48,-.20),(.66,.12),(.48,.04),(.32,.06)],G);p.e(.62,-.66,.18,c=G)
@motif
def wave(p):
 for y,c in((-.30,R),(.10,G),(.50,R)):p.line([(-1+i*.1,y+.16*math.sin(i*pi*.2*1.0)) for i in range(21)],.16,c)
@motif
def house(p):p.poly([(-.64,-.05),(.64,-.05),(.64,.84),(-.64,.84)],G);p.poly([(0,-.90),(.92,.02),(-.92,.02)],R);p.poly([(-.18,.84),(-.18,.32),(.18,.32),(.18,.84)],R);p.heart(0,-.30,.2,G)
@motif
def camper(p):p.poly([(-.95,-.30),(-.78,-.52),(.72,-.52),(.95,-.05),(.95,.50),(-.95,.50)],R);p.poly([(-.78,-.36),(-.20,-.36),(-.20,-.02),(-.78,-.02)],G);p.poly([(-.06,-.36),(.56,-.36),(.74,-.02),(-.06,-.02)],G);p.line([(-.95,.14),(.95,.14)],.07,G);[(p.e(x,.52,.24,c=B),p.e(x,.52,.10,c=G)) for x in(-.5,.5)]
@motif
def note(p):p.e(-.42,.62,.30,.22,R,-.3);p.e(.48,.42,.30,.22,R,-.3);p.line([(-.16,.58),(-.16,-.62),(.72,-.82),(.72,.38)],.12,R);p.line([(-.16,-.48),(.72,-.68)],.22,R)
@motif
def guitar(p):p.line([(.10,-.05),(.72,-.80)],.15,B);p.e(-.18,.24,.44,.40,R,-.8);p.e(-.42,.52,.48,.44,R);p.e(-.24,.32,.16,c=B);p.line([(.62,-.90),(.90,-.72)],.16,B)
@motif
def camera(p):p.poly([(-.90,-.36),(-.42,-.36),(-.28,-.62),(.28,-.62),(.42,-.36),(.90,-.36),(.90,.62),(-.90,.62)],R);p.e(0,.12,.40,c=G);p.e(0,.12,.27,c=B);p.e(-.08,.04,.08,c=G)
@motif
def ball(p):p.e(0,0,.92,c=G);p.star(0,0,.34,B,5,.80);[p.poly([(math.cos(a+d)*r,math.sin(a+d)*r) for r,d in((.90,-.24),(.90,.24),(.66,.16),(.66,-.16))],B) for a in [2*pi*i/5-pi/2 for i in range(5)]];[p.line([(.30*math.cos(a),.30*math.sin(a)),(.68*math.cos(a),.68*math.sin(a))],.05,B) for a in [2*pi*i/5-pi/2 for i in range(5)]]
@motif
def tennis(p):p.e(0,0,.90,c=R);p.arc(-1.0,0,.80,-.27*pi,.27*pi,.09,G);p.arc(1.0,0,.80,.73*pi,1.27*pi,.09,G)
@motif
def smile(p):p.e(0,0,.92,c=R);p.e(-.32,-.22,.11,.17,B);p.e(.32,-.22,.11,.17,B);p.arc(0,.04,.50,.10*pi,.90*pi,.09,B)
@motif
def peace(p):p.arc(0,0,.80,0,2*pi,.15,R);p.line([(0,-.8),(0,.8)],.14,R);p.line([(0,.05),(-.56,.56)],.14,R);p.line([(0,.05),(.56,.56)],.14,R)
@motif
def rainbow(p):[p.arc(0,.42,r,pi,2*pi,.17,c) for r,c in((.86,R),(.68,G),(.50,B),(.32,R))];p.e(-.62,.50,.32,.20,G);p.e(.62,.50,.32,.20,G)
@motif
def pumpkin(p):p.line([(0,-.55),(.08,-.92)],.16,B);p.e(-.46,.12,.44,.62,R);p.e(.46,.12,.44,.62,R);p.e(0,.12,.46,.68,R);[p.poly([(q*.18,-.05),(q*.50,-.05),(q*.34,-.32)],B) for q in(-1,1)];p.poly([(-.50,.22),(-.25,.32),(-.12,.22),(.12,.34),(.25,.22),(.50,.22),(.28,.56),(-.28,.56)],B)
@motif
def ghost(p):p.poly([(-.66,.85)]+[(.66*math.cos(t),-.22+.72*math.sin(t)) for t in [pi+pi*i/24 for i in range(25)]]+[(.66,.85),(.42,.62),(.22,.85),(0,.62),(-.22,.85),(-.42,.62)],G);p.e(-.22,-.24,.10,.16,B);p.e(.22,-.24,.10,.16,B);p.e(0,.10,.11,.15,B)
@motif
def snowman(p):p.e(0,.46,.54,c=G);p.e(0,-.26,.38,c=G);p.line([(-.42,-.52),(.42,-.52)],.10,B);p.poly([(-.26,-.54),(.26,-.54),(.24,-.98),(-.24,-.98)],B);p.e(-.13,-.30,.05,c=B);p.e(.13,-.30,.05,c=B);p.poly([(0,-.22),(.32,-.14),(0,-.10)],R);p.line([(-.30,.04),(.30,.04)],.13,R);[p.e(0,y,.05,c=B) for y in(.32,.56)]
@motif
def gift(p):p.poly([(-.74,-.12),(.74,-.12),(.74,.88),(-.74,.88)],R);p.poly([(-.86,-.36),(.86,-.36),(.86,-.06),(-.86,-.06)],R);p.poly([(-.13,-.36),(.13,-.36),(.13,.88),(-.13,.88)],G);p.e(-.32,-.60,.32,.18,G,.5);p.e(.32,-.60,.32,.18,G,-.5)
@motif
def egg(p):p.poly([(.62*math.sin(t)*(1-.16*math.cos(t)),.06-.86*math.cos(t)) for t in [2*pi*i/40 for i in range(41)]],G);p.line([(-.56,-.02),(-.34,.14),(-.12,-.02),(.10,.14),(.32,-.02),(.54,.12)],.11,R);[p.e(x,-.40,.08,c=R) for x in(-.24,0,.24)];[p.e(x,.48,.08,c=B) for x in(-.24,0,.24)]
@motif
def candy(p):p.poly([(-.40,0),(-1,-.44),(-.86,0),(-1,.44)],R);p.poly([(.40,0),(1,-.44),(.86,0),(1,.44)],R);p.e(0,0,.50,c=G);[p.poly([(0,0),(.5*math.cos(a),.5*math.sin(a)),(.5*math.cos(a+.52),.5*math.sin(a+.52))],R) for a in [2*pi*i/6 for i in range(6)]]
@motif
def clover(p):
 p.line([(0,.1),(.20,.98)],.09,R)
 for k in range(4):
  a=pi/4+k*pi/2;c=math.cos(a);s=math.sin(a);p.e(.42*c-.17*s,.42*s+.17*c,.30,c=R);p.e(.42*c+.17*s,.42*s-.17*c,.30,c=R);p.line([(.10*c,.10*s),(.52*c,.52*s)],.05,G)
@motif
def cross(p):p.poly([(-.24,-.8),(.24,-.8),(.24,-.24),(.8,-.24),(.8,.24),(.24,.24),(.24,.8),(-.24,.8),(-.24,.24),(-.8,.24),(-.8,-.24),(-.24,-.24)],R)
@motif
def feather(p):p.e(.05,-.10,.26,.80,R,.35);p.line([(-.36,.95),(.30,-.78)],.05,G);[p.line([(-.02+q*.02+.02*i,.05-.14*i),(-.02+q*.24+.05*i,-.10-.14*i)],.03,G) for i in range(4) for q in(-1,1)]
@motif
def kite(p):p.poly([(0,-1),(.56,-.30),(0,.50),(-.56,-.30)],R);p.poly([(0,-1),(.56,-.30),(0,-.30)],G);p.poly([(0,.50),(-.56,-.30),(0,-.30)],G);p.line([(0,.5),(.2,.7),(-.1,.85),(.1,1)],.05,B)
@motif
def bowtie(p):p.poly([(0,0),(-.92,-.50),(-.92,.50)],R);p.poly([(0,0),(.92,-.50),(.92,.50)],R);p.e(0,0,.22,.26,G)
@motif
def whale(p):p.e(-.10,.18,.78,.54,R);p.poly([(.5,.2),(.80,-.30),(.62,-.62),(.86,-.52),(1.05,-.66),(1.0,-.28),(.74,.36)],R);p.e(-.25,.40,.56,.26,G);p.e(-.56,.10,.07,c=B);p.arc(-.36,-.62,.16,pi,1.9*pi,.06,B);p.arc(-.04,-.62,.16,1.1*pi,2*pi,.06,B)
@motif
def llama(p):p.poly([(-.42,.95),(-.36,.05),(-.40,-.52),(-.30,-.62),(-.34,-.98),(-.16,-.66),(.10,-.66),(.24,-.98),(.24,-.58),(.32,-.40),(.28,.0),(.40,.95)],G);p.e(-.06,-.22,.26,.20,R);eyes(p,.13,-.46,.05);p.e(-.06,-.26,.07,.05,B);p.line([(-.36,.30),(.32,.30)],.14,R);[p.e(x,.44,.05,c=R) for x in(-.25,-.02,.2)]
# ------------------------------------------------------------------
def canvas(bg=N):im=Image.new('RGB',(S,S),bg);return im,ImageDraw.Draw(im)
def save(im,name,size=D):im.resize((size,size),Image.BOX if im.mode!='RGBA' else Image.LANCZOS).save(OUT/f'{name}.png',optimize=True)
def wrap(d,x,y,r,f,a=0.,tint=None):
 for dx in(-S,0,S):
  for dy in(-S,0,S):
   if -r*1.4<x+dx<S+r*1.4 and -r*1.4<y+dy<S+r*1.4:f(Pen(d,x+dx,y+dy,r,a,tint))
def scatter(f,r=.125,n=2,turn=.35,seed=1,extra=None):
 im,d=canvas();q=random.Random(seed)
 for i in range(n):
  for j in range(n):
   for k in(0,1):x=(i+.25+.5*k)/n*S;y=(j+.25+.5*k)/n*S;wrap(d,x,y,r*S,f,q.uniform(-turn,turn))
 if extra:
  for i in range(n):
   for j in range(n):
    for k in(0,1):x=(i+.25+.5*k)/n*S;y=(j+.75-.5*k)/n*S;wrap(d,x,y,r*S*.30,extra)
 return im
dot=lambda p:p.e(0,0,.8,c=G)
def field(f):
 """A pattern from a formula: gives the three colours for every point, u and v going once round."""
 v,u=np.mgrid[0:S,0:S]/S;out=np.zeros((S,S,3),np.uint8)
 for i,m in enumerate(f(u,v)):
  if m is not None:out[...,i]=np.where(m,255,0)
 for i in range(3):
  for j in range(i):out[...,j][out[...,i]>0]=0
 return Image.fromarray(out)
def tri(x):return np.abs((x%1)-.5)*2
def geo():
 P={}
 P['stripes']=field(lambda u,v:((v*4)%1<.5,None,None));P['thinstripes']=field(lambda u,v:((v*8)%1<.30,None,None));P['widestripes']=field(lambda u,v:((v*2)%1<.5,None,None));P['pinstripes']=field(lambda u,v:((u*8)%1<.10,None,None));P['vstripes']=field(lambda u,v:((u*4)%1<.5,None,None));P['sailor']=field(lambda u,v:((v*5)%1<.34,None,None));P['trio']=field(lambda u,v:(((v*3)%1<.24),((v*3)%1>.40)&((v*3)%1<.52),None))
 dith=lambda m,u,v,k=64:m&(((u*k).astype(int)+(v*k).astype(int))%2==0)
 P['gingham']=field(lambda u,v:(((u*6)%1<.5)&((v*6)%1<.5)|dith(((u*6)%1<.5)^((v*6)%1<.5),u,v,96),None,None))
 P['plaid']=field(lambda u,v:(((u*2)%1<.36)&((v*2)%1<.36)|dith(((u*2)%1<.36)^((v*2)%1<.36),u,v,96),(np.abs((u*2)%1-.66)<.022)|(np.abs((v*2)%1-.66)<.022),None))
 P['tartan']=field(lambda u,v:(((u*2)%1<.30)&((v*2)%1<.30)|dith(((u*2)%1<.30)^((v*2)%1<.30),u,v,96),(np.abs((u*2)%1-.15)<.018)|(np.abs((v*2)%1-.15)<.018),(np.abs((u*2)%1-.55)<.035)|(np.abs((v*2)%1-.55)<.035)|(np.abs((u*2)%1-.72)<.035)|(np.abs((v*2)%1-.72)<.035)))
 P['windowpane']=field(lambda u,v:((np.abs((u*3)%1-.5)<.035)|(np.abs((v*3)%1-.5)<.035),None,None))
 P['checker']=field(lambda u,v:(((u*6).astype(int)+(v*6).astype(int))%2==0,None,None));P['argyle']=field(lambda u,v:((tri(u*2)+tri(v*2))<1,(np.abs(tri(u*2+.5)+tri(v*2+.5)-1.0-0*u)<.035),None))
 P['zigzag']=field(lambda u,v:((v*4+tri(u*4)*.6)%1<.36,None,None));P['chevron']=field(lambda u,v:((v*4+tri(u*2)*1.0)%1<.5,None,None));P['waves']=field(lambda u,v:((v*5+.22*np.sin(u*4*pi*2))%1<.36,None,None));P['scales']=field(lambda u,v:(scale(u,v),None,None))
 P['houndstooth']=field(lambda u,v:(hound(u,v),None,None));P['diamonds']=field(lambda u,v:((tri(u*4)+tri(v*4))<.62,None,None));P['triangles']=field(lambda u,v:((v*5)%1>tri(u*5+.5*((v*5).astype(int)%2)),None,None));P['honeycomb']=field(lambda u,v:(hexa(u,v),None,None))
 P['bricks']=field(lambda u,v:(((v*8)%1<.12)|((u*4+.5*((v*8).astype(int)%2))%1<.06),None,None));P['grid']=field(lambda u,v:(((u*8)%1<.10)|((v*8)%1<.10),None,None))
 n=noisef(5,1);n2=noisef(6,2);P['camo']=field(lambda u,v:((n>.52)&(n2<.60),None,n2>.62));P['cow']=field(lambda u,v:(None,None,noisef(4,7)>.585));P['cowtwo']=field(lambda u,v:(noisef(4,9)>.585,None,None));P['zebra']=field(lambda u,v:(None,None,np.sin((v*7+noisef(3,4)*2.4)*2*pi)>.15));P['tiger']=field(lambda u,v:(None,None,(np.sin((v*6+noisef(4,5)*1.8)*2*pi)>.62)))
 im,d=canvas();q=random.Random(4)
 for i in range(5):
  for j in range(5):
   x=(i+.5*(j%2)+q.uniform(-.1,.1))/5*S;y=(j+q.uniform(-.1,.1))/5*S;a=q.uniform(0,6);wrap(d,x,y,.085*S,lambda p:[p.arc(0,0,.62,k,k+1.5,.40,B) for k in(0,2.2,4.2)]+[p.e(0,0,.40,c=R)],a)
 P['leopard']=im
 im,d=canvas()
 for i in range(6):
  for j in range(6):wrap(d,(i+.5*(j%2))/6*S,(j+.25)/6*S,.030*S,lambda p:p.e(0,0,1,c=R))
 P['dots']=im;im,d=canvas()
 for i in range(3):
  for j in range(4):wrap(d,(i+.5*(j%2)+.25)/3*S,(j+.5)/4*S,.085*S,lambda p:p.e(0,0,1,c=R))
 P['bigdots']=im;im,d=canvas();q=random.Random(8)
 for i in range(90):c=(R,G,B)[i%3];wrap(d,q.random()*S,q.random()*S,.022*S,(lambda c:lambda p:p.poly([(-1,-.5),(1,-.5),(1,.5),(-1,.5)],c))(c),q.uniform(0,6))
 P['confetti']=im;im,d=canvas();q=random.Random(3)
 for i in range(70):wrap(d,q.random()*S,q.random()*S,q.uniform(.006,.016)*S,lambda p:p.e(0,0,1,c=G))
 for i in range(9):wrap(d,q.random()*S,q.random()*S,.035*S,lambda p:p.star(0,0,1,R,4,.3))
 P['starry']=im;im,d=canvas();q=random.Random(5)
 for i in range(46):wrap(d,q.random()*S,q.random()*S,q.uniform(.02,.055)*S,(lambda c:lambda p:p.e(0,0,1,q.uniform(.7,1),c,q.uniform(0,3)))((R,R,G)[i%3]))
 P['splash']=im
 # Folk bands, as on a knitted sweater: rows of small squares.
 rows=['x...x...','.x.x.x.x','..x...x.','........','xxxxxxxx','........','...x...x','..xxx.x.','.xx.xx..','..xxx.x.','...x...x','........','oooooooo','........','.o...o..','ooo.ooo.','.o...o..','........','xxxxxxxx','........']
 P['nordic']=grid(rows,3,40);P['fairisle']=grid(['x.x.x.x.','.x.x.x.x','........','o...o...','.o.o.o.o','..o...o.','........','xxxxxxxx','x.xx.x.x','xxxxxxxx','........','...o....','..ooo...','...o....','........','x.x.x.x.'],3,32)
 return P
def noisef(k,seed):
 g=np.random.default_rng(seed).random((k,k));t=np.arange(S)/S*k;i=t.astype(int);f=t-i;f=f*f*(3-2*f);a=g[i%k][:,i%k];b=g[(i+1)%k][:,i%k];c=g[i%k][:,(i+1)%k];d=g[(i+1)%k][:,(i+1)%k];F=f[:,None];H=f[None,:];o=(a*(1-F)+b*F)*(1-H)+(c*(1-F)+d*F)*H
 g=np.random.default_rng(seed+50).random((2*k,2*k));t=np.arange(S)/S*2*k;i=t.astype(int);f=t-i;f=f*f*(3-2*f);K=2*k;F=f[:,None];H=f[None,:];o2=(g[i%K][:,i%K]*(1-F)+g[(i+1)%K][:,i%K]*F)*(1-H)+(g[i%K][:,(i+1)%K]*(1-F)+g[(i+1)%K][:,(i+1)%K]*F)*H
 return o*.68+o2*.32
def scale(u,v):y=v*6;r=y.astype(int);x=u*6+.5*(r%2);d=np.hypot((x%1)-.5,(y%1)-.0);return np.abs(d-.5)<.06
def hound(u,v):x=(u*24).astype(int)%4;y=(v*24).astype(int)%4;p=np.array([[1,1,1,0],[1,1,1,1],[1,1,0,0],[0,1,0,0]]);return p[y,x]==1
def hexa(u,v):
 x=u*6;y=v*4*1.0;best=np.full(u.shape,9.);sec=np.full(u.shape,9.)
 for i in range(-1,8):
  for j in range(-1,10):
   cx=i+.5*(j%2);cy=j*.5;d=np.maximum(np.abs(x-cx),np.abs(x-cx)*.5+np.abs(y-cy)*1.5*.8660*1.155);sec=np.where(d<best,best,np.minimum(sec,d));best=np.minimum(best,d)
 return (sec-best)<.14
def grid(rows,rep,n):
 im,d=canvas();w=len(rows[0])*rep;h=len(rows);k=S/w;m=S/(h*round(S/k/h) or 1)
 reps=max(1,round(S/(k*h)));m=S/(h*reps)
 for j in range(h*reps):
  for i in range(w):
   c=rows[j%h][i%len(rows[0])]
   if c!='.':d.rectangle([i*k,j*m,(i+1)*k-1,(j+1)*m-1],fill=R if c=='x' else G)
 return im
def font(size):
 f=sorted(Path('client').rglob('*.ttf'))+sorted(Path('client').rglob('*.otf'));b=[x for x in f if 'xtra' in x.name or 'lack' in x.name or 'Bold' in x.name] or f;return ImageFont.truetype(str(b[0]),size)
WORDS=['WOOF','MEOW','RESCUE','PAW CLUB','HELLO','ADOPT LOVE','BE KIND','GOOD DOG','CAT NAP','VET TEAM','HAPPY','07','23','99','10']
def words():
 for w in WORDS:
  im,d=canvas();L=w.split(' ');size=560 if len(w)==2 else 300 if len(L)==1 and len(w)<=4 else 236 if len(L)==1 else 270;f=font(size)
  while max(d.textlength(t,font=f) for t in L)>S*.96:size-=8;f=font(size)
  h=size*.98;y=S/2-h*len(L)/2
  for i,t in enumerate(L):x=(S-d.textlength(t,font=f))/2;d.text((x,y+i*h-size*.12),t,font=f,fill=R if i%2==0 else G,stroke_width=int(size*.035),stroke_fill=R if i%2==0 else G)
  save(im,'w_'+w.lower().replace(' ','_'))
def special():
 """In their own colours."""
 v,u=np.mgrid[0:S,0:S]/S;hx=lambda c:np.array([int(c[i:i+2],16) for i in(0,2,4)],float);mixc=lambda st,t:np.stack([np.interp(t,[a for a,_ in st],[hx(c)[k] for _,c in st]) for k in range(3)],-1);I=lambda a:Image.fromarray(np.clip(a,0,255).astype(np.uint8));o={}
 rb=['e8505b','f0963c','ffd24a','7cc05a','4c9fd8','8a6bd0'];o['x_rainbow']=I(np.array([hx(c) for c in rb])[(v*6).astype(int)%6]);o['x_pastel']=I(np.array([hx(c) for c in['f7b6c8','fbd9a8','fbf0ae','bfe6b8','b4dcf2','d6c2f0']])[(v*6).astype(int)%6])
 n=noisef(4,11);n2=noisef(6,12);a=mixc([(0,'17163a'),(.45,'2c2f66'),(.62,'5a3f94'),(.78,'b0529c'),(1,'f2a0b8')],n*.8+n2*.25);im=I(a);d=ImageDraw.Draw(im);q=random.Random(2)
 for i in range(170):wrap(d,q.random()*S,q.random()*S,q.uniform(.002,.007)*S,lambda p:p.e(0,0,1,c=G),tint=lambda c:(255,250,235))
 for i in range(8):wrap(d,q.random()*S,q.random()*S,.026*S,lambda p:p.star(0,0,1,R,4,.22),tint=lambda c:(255,240,190))
 o['x_galaxy']=im
 w=v*1.0+.10*np.sin(u*2*pi)+.05*np.sin(u*6*pi+1);a=mixc([(0,'10243f'),(.25,'17506a'),(.45,'2fb38a'),(.58,'9be8a8'),(.72,'5a7fd0'),(.88,'6a3f9c'),(1,'10243f')],w%1);o['x_aurora']=I(a)
 r=np.hypot(u-.5,v-.5);t=(np.arctan2(v-.5,u-.5)/(2*pi)+r*2.2)%1;T=[hx(c) for c in['f06a9a','ffc04a','62c8a0','4c9fe0','9a70d8']];o['x_tiedye']=I(mixc([(i/5,c) for i,c in enumerate(['f06a9a','ffc04a','62c8a0','4c9fe0','9a70d8'])]+[(1,'f06a9a')],t)*(.88+.20*noisef(8,3)[...,None]))
 o['x_sunset']=I(mixc([(0,'ff8a5a'),(.35,'ffb86a'),(.55,'f58aa0'),(.8,'8a6bc8'),(1,'ff8a5a')],v));o['x_ocean']=I(mixc([(0,'bfeee8'),(.4,'5cc4d0'),(.75,'2f7fb8'),(1,'bfeee8')],(v+.03*np.sin(u*4*pi))%1));o['x_marble']=I(mixc([(0,'fbf7f0'),(.5,'f2ece4'),(.62,'c9c2bc'),(.68,'f4efe8'),(1,'fbf7f0')],(np.abs(np.sin((u+v*1.0+noisef(5,21)*1.6)*2*pi)))))
 im=Image.new('RGB',(S,S),(255,250,240));d=ImageDraw.Draw(im);q=random.Random(6);C=['e8505b','f0963c','ffcf55','f29ab8','7a5fb0','4c8fc0']
 for i in range(26):c=tuple(int(x) for x in hx(C[i%6]));x,y=q.random()*S,q.random()*S;wrap(d,x+30,y+34,.045*S,lambda p:p.e(0,0,1.1,.4,R,.8),tint=lambda _:(96,150,82));wrap(d,x,y,.060*S,M['flower'],q.uniform(0,2),lambda k,c=c:c if k==R else (255,226,130))
 o['x_meadow']=im
 im=Image.new('RGB',(S,S),(58,40,86));d=ImageDraw.Draw(im)
 for i,(c,c2) in enumerate((('f0963c','2a2833'),('fff6e6','2a2833'),('7cc05a','2a2833'),('e8505b','2a2833'))):wrap(d,(i%2+.25+.5*(i//2)*.0)/2*S+(i//2)*S*.02,(i//2+.5)/2*S,.17*S,M[['pumpkin','ghost','cat','moon'][i]],0,lambda k,c=c:tuple(int(x) for x in(hx(c) if k==R else hx('fff6e6') if k==G else hx('2a2833'))))
 o['x_spooky']=im
 for n_,im in o.items():save(im,n_,128 if n_ in('x_rainbow','x_pastel','x_sunset','x_ocean') else D)
# ------------------------------------------------------------------ paint for the face
def face():
 """The chart of the face from ear to ear: 0.44 heads wide; the eyes are at .33 and .67 of the width, the mouth at .68 down."""
 O={}
 def new():im=Image.new('RGBA',(S,S),(0,0,0,0));return im,ImageDraw.Draw(im)
 col=lambda c,a=255:tuple(int(c[i:i+2],16) for i in(0,2,4))+(a,)
 X=lambda x:(x/.44+.5)*S;Y=lambda y:(.5-(y+.02)/.44)*S;at=lambda d,x,y,r,a=0.,t=None:Pen(d,X(x),Y(y),r/.44*S,a,t)
 K=lambda m:(lambda c:m.get(c,c))
 def both(f):
  im,d=new()
  for q in(-1,1):f(d,q)
  return im
 whisk=lambda d,c='2a2228':[at(d,q*.075,-.062+z*.012,.05,0,K({B:col(c)})).line([(q*-.1,0),(q*.95,z*-.28)],.055,B) for q in(-1,1) for z in(-1,0,1)]
 def nose(d,c,r=.0155):at(d,0,-.044,r,0,K({R:col(c)})).poly([(-1.1,-.7),(1.1,-.7),(.35,.7),(-.35,.7)],R)
 im,d=new();whisk(d);nose(d,'e8708a');O['cat']=im
 im,d=new()
 for q in(-1,1):
  at(d,q*.075,.030,.075,0,K({R:col('f0963c',235)})).e(0,0,.95,1.0,R)
  for i in range(4):a=-.9+i*.55;p=at(d,q*.075,.03,.075,0,K({B:col('2a2228')}));p.poly([(q*.98*math.cos(a),-.98*math.sin(a)),(q*1.45*math.cos(a+.08),-1.45*math.sin(a+.08)),(q*.98*math.cos(a+.22),-.98*math.sin(a+.22))],B)
 at(d,0,.14,.035,0,K({B:col('2a2228')})).poly([(-.9,-.6),(0,.3),(.9,-.6),(0,-.1)],B);at(d,0,.115,.03,0,K({B:col('2a2228')})).poly([(-.8,-.6),(0,.3),(.8,-.6),(0,-.1)],B);nose(d,'2a2228');whisk(d);O['tiger']=im
 im,d=new();at(d,0,-.095,.075,0,K({G:col('fffaf2',235)})).e(0,0,1.0,.55,G);at(d,.075,.03,.060,0,K({R:col('8a5a3a',235)})).e(0,0,1.0,1.1,R);nose(d,'2a2228',.018);[at(d,q*(.03+.014*i),-.078-.006*(i%2),.0032,0,K({B:col('2a2228')})).e(0,0,1,c=B) for q in(-1,1) for i in range(3)];O['dog']=im
 im,d=new();[at(d,q*.075,-.062+z*.012,.05,0,K({B:col('5a4a50')})).line([(q*-.1,0),(q*.95,z*-.28)],.05,B) for q in(-1,1) for z in(-1,0,1)];nose(d,'f29ab8',.017);[at(d,q*.108,-.045,.022,0,K({R:col('f7b6c8',200)})).e(0,0,1,c=R) for q in(-1,1)];O['bunny']=im
 im,d=new();[at(d,q*.055,-.02,.105,0,K({R:col('f0843c',230)})).poly([(q*-.5,-.9),(q*1.1,-1.0),(q*1.3,.2),(q*.5,.6),(0,.1)],R) for q in(-1,1)];nose(d,'2a2228',.018);[at(d,q*.09,-.075,.04,0,K({G:col('fffaf2',230)})).e(0,0,1.2,.7,G) for q in(-1,1)];O['fox']=im
 im,d=new();[at(d,q*.076,.026,.058,0,K({B:col('2a2228',240)})).e(0,0,1.0,1.15,B,q*.4) for q in(-1,1)];nose(d,'2a2228',.018);O['panda']=im
 im,d=new()
 for q in(-1,1):
  p=at(d,q*.094,.020,.082,0,K({R:col('8a6bd0',235),G:col('6fd0e0',240),B:col('2a2850')}))
  p.poly([(q*-.75,.1),(q*-.4,-1.1),(q*.9,-1.35),(q*1.15,-.3),(q*.55,.2),(q*.95,.7),(q*.3,1.25),(q*-.35,.7)],B);p.poly([(q*-.62,.05),(q*-.32,-.98),(q*.82,-1.22),(q*1.03,-.34),(q*.42,.18),(q*.82,.70),(q*.28,1.12),(q*-.26,.62)],R);p.e(q*.55,-.85,.24,.18,G);p.e(q*.35,.72,.16,c=G)
 at(d,0,.03,.05,0,K({B:col('2a2850')})).line([(0,-1.2),(0,.4)],.16,B);O['butterfly']=im
 im,d=new();[at(d,.105+.0*i,-.030-.0*i,.030,0,K({R:col(c)})).star(0,0,s_,R,5,.45) for i,(c,s_) in enumerate((('ffcf55',1.),))];at(d,.140,.0,.014,0,K({R:col('ffcf55')})).star(0,0,1,R);at(d,.075,-.066,.012,0,K({R:col('ffcf55')})).star(0,0,1,R);O['stars']=im
 im,d=new();[at(d,q*.108,-.045,.026,0,K({R:col('e8505b')})).heart(0,0,1,R) for q in(-1,1)];O['hearts']=im
 im,d=new();[at(d,q*.110,-.040,.032,0,None).arc(0,.5,r,pi,2*pi,.20,col(c)) for q in(-1,1) for r,c in((1.0,'e8505b'),(.80,'f0963c'),(.60,'ffd24a'),(.40,'7cc05a'),(.2,'4c9fd8'))];O['rainbow']=im
 im,d=new();[at(d,q*.108,-.048,.030,0,K({R:col('f29ab8'),G:col('ffe27a')})).petal(0,0,.95,6,R) or at(d,q*.108,-.048,.030,0,K({G:col('ffe27a')})).e(0,0,.28,c=G) for q in(-1,1)];O['flowers']=im
 im,d=new();[at(d,q*.108,-.045,.028,0,K({R:col('6b4a3a')})).e(0,.3,.52,.42,R) or [at(d,q*.108,-.045,.028,0,K({R:col('6b4a3a')})).e(x,y,.19,.26,R) for x,y in((-.66,-.12),(-.25,-.52),(.25,-.52),(.66,-.12))] for q in(-1,1)];O['paws']=im
 im,d=new();[at(d,q*.100,-.040-.018*i,.030,0,K({R:col(c)})).line([(-1,0),(1,0)],.42,R) for q in(-1,1) for i,c in enumerate(('e8505b','fffaf2','4c6fc0'))];O['fanstripes']=im
 im,d=new();at(d,.075,.03,.105,0,K({R:col('e8505b'),B:col('4c8fd8')})).poly([(.15,-1.2),(-.42,.12),(-.02,.12),(-.18,1.15),(.52,-.16),(.10,-.16)],R);O['bolt']=im
 im,d=new();at(d,0,.026,.10,0,K({R:col('2f3a66',240)})).poly([(-1.62,-.42),(-.6,-.66),(0,-.42),(.6,-.66),(1.62,-.42),(1.5,.40),(.7,.58),(0,.22),(-.7,.58),(-1.5,.40)],R);O['hero']=im
 im,d=new();q_=random.Random(3);[at(d,q*(.06+.075*q_.random()),-.055+.05*q_.random(),.004+.004*q_.random(),0,K({G:col('ffe9a8',240)})).star(0,0,1,G,4,.3) for q in(-1,1) for _ in range(16)];O['glitter']=im
 im,d=new();[at(d,q*.076,.075-.0*i,.012-.0*i,0,None).e((i-1.5)*1.6,(-.6 if i in(1,2) else .2),.42,c=col('e6f4ff')) for q in(-1,1) for i in range(4)];[at(d,q*.076,-.012,.012,0,None).e((i-1.5)*1.5,(.6 if i in(1,2) else 0),.40,c=col('e6f4ff')) for q in(-1,1) for i in range(4)];O['pearls']=im
 im,d=new();[at(d,q*.095,-.052+.010*i,.036,0,None).line([(-.9,.2*(i%2)),(.9,-.2*(i%2))],.10,col('c9c2bc' if i%2 else '8a5a3a')) for q in(-1,1) for i in range(1)];[at(d,q*.10,-.048,.030,0,None).e(0,0,1,.62,col('7a5636',190)) for q in(-1,1)];O['mud']=im
 im,d=new();[at(d,q*.076,.03,.062,0,K({B:col('2a2228',235)})).e(0,0,.92,1.05,B) for q in(-1,1)];[at(d,x,-.100,.012,0,None).line([(0,-1.1),(0,1.1)],.22,col('2a2228')) for x in(-.05,-.033,-.016,0,.016,.033,.05)];nose(d,'2a2228',.017);O['skeleton']=im
 im,d=new();[at(d,q*.108,-.050,.028,0,K({R:col('f0843c'),B:col('2a2228')})) and M['pumpkin'](at(d,q*.108,-.050,.028,0,K({R:col('f0843c'),B:col('2a2228')}))) for q in(-1,1)];O['pumpkins']=im
 im,d=new();[M['snowflake'](at(d,x,y,r,.2,K({G:col('eaf6ff')}))) for x,y,r in((-.108,-.040,.028),(.108,-.040,.028),(0,.130,.022),(-.15,.0,.012),(.15,.0,.012))];O['snow']=im
 im,d=new();nose(d,'e8303c',.024);[at(d,q*.108,-.05,.022,0,K({R:col('f7a0a8',180)})).e(0,0,1,c=R) for q in(-1,1)];O['reindeer']=im
 im,d=new();[at(d,q*(.085+.022*(i%3)),-.045-.016*(i//3)+.030,.0085,0,None).e(0,0,1,.8,col('58b88a',225)) for q in(-1,1) for i in range(9)];O['scales']=im
 im,d=new();[M['bee'](at(d,q*.108,-.045,.028,q*.3,K({R:col('ffcf55'),B:col('2a2228'),G:col('eaf6ff')}))) for q in(-1,1)];O['bees']=im
 im,d=new();[M['leaf'](at(d,q*x,y,r,q*a,K({R:col('6fae5a'),G:col('d8eeb8')}))) for q in(-1,1) for x,y,r,a in((.120,.085,.024,.9),(.145,.055,.022,1.4),(.092,.112,.022,.5))];[at(d,q*.135,.095,.012,0,K({R:col('f29ab8')})).petal(0,0,1,5,R) for q in(-1,1)];O['fairy']=im
 im,d=new();at(d,0,-.030,.09,0,None).arc(0,-.1,1.0,-.95*pi,-.05*pi,.05,col('ffcf55'),.55);[at(d,x,.105+y,.011,0,None).e(0,0,.9,1.2,col(c)) for x,y,c in((0,.012,'e8505b'),(-.045,.004,'4c9fd8'),(.045,.004,'4c9fd8'))];O['gems']=im
 im,d=new();[at(d,q*.108,-.045,.030,0,None).line([(-.8,-.35+.7*i),(.8,-.35+.7*i)],.34,col('2a2228')) for q in(-1,1) for i in range(1,2)];O['team']=im
 im,d=new();at(d,0,-.115,.10,0,None).arc(0,-.42,1.0,.18*pi,.82*pi,.30,col('fffaf2',245),.62);O['whitebeard']=im
 im,d=new();[at(d,q*.050,-.072,.045,0,None).arc(0,0,.7,.1*pi if q<0 else 0,pi if q<0 else .9*pi,.20,col('2a2228')) for q in(-1,1)];O['paintstache']=im
 for k,im in O.items():im.resize((D,D),Image.LANCZOS).save(OUT/f'p_{k}.png',optimize=True)
 return list(O)
def imports():
 """Prints are seen from close by and from far away, so the game needs smaller copies of each."""
 for f in OUT.glob('*.png'):
  g=Path(str(f)+'.import');t=g.read_text() if g.exists() else '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n'%f.relative_to('client')
  g.write_text(t.replace('mipmaps/generate=false','mipmaps/generate=true').replace('detect_3d/compress_to=1','detect_3d/compress_to=0'))
if __name__=='__main__':
 OUT.mkdir(parents=True,exist_ok=True)
 for k,f in M.items():
  im,d=canvas();f(Pen(d,S/2,S/2,S*.44));save(im,'f_'+k);save(scatter(f,.118,2,.35,len(k),dot if k not in('snowflake','cloud','bone') else None),'t_'+k)
 for k,im in geo().items():save(im,'t_'+k)
 words();special();p=face();imports();print(len(list(OUT.glob('*.png'))),'pictures',sum(f.stat().st_size for f in OUT.glob('*.png'))//1024,'kB',len(M),'motifs')
 if 'sheet' in sys.argv:
  F=sorted(OUT.glob('*.png'));w=22;n=len(F);o=Image.new('RGB',(w*84,(n//w+1)*84),(120,120,130))
  for i,f in enumerate(F):
   a=Image.open(f);
   if a.mode=='RGBA':b=Image.new('RGB',a.size,(230,190,160));b.paste(a,(0,0),a);a=b
   elif f.name[0]!='x':
    q=np.asarray(a,float)/255;bg=np.array([.30,.56,.75]);al=np.clip(q.sum(-1,keepdims=True),0,1);a=Image.fromarray(((bg*(1-al)+np.array([1,.81,.33])*q[...,:1]+q[...,1:2]*.95+np.array([.1,.1,.12])*q[...,2:3]).clip(0,1)*255).astype(np.uint8))
   o.paste(a.resize((80,80),Image.LANCZOS),(i%w*84+2,i//w*84+2))
  o.save('.local/prints.png')
