extends RefCounted
# ألوان الملعب واللاعيبة والجمهور
const MAN = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D uNum : filter_linear_mipmap, repeat_disable; uniform sampler2D uFace : filter_linear, repeat_enable;
uniform vec4 p_c1 = vec4(.5);
uniform vec4 p_c2 = vec4(.5);
uniform vec4 p_sh = vec4(.5);
uniform vec4 p_so = vec4(.5);
uniform vec4 p_sk = vec4(.5);
uniform vec4 p_hc = vec4(.5);
uniform vec4 p_gd = vec4(.5);
uniform vec4 p_bt = vec4(.5);
uniform vec4 p_b2 = vec4(.5);
uniform vec4 p_nc = vec4(.5);
uniform vec4 p_gl = vec4(.5);
uniform vec4 p_v = vec4(.5);
uniform vec4 p_fc = vec4(0.0); uniform vec4 p_ex = vec4(0.0); uniform float uQ = 1.0; uniform float uNight = 0.0;
varying vec3 vP; varying vec3 vL; varying vec3 vN; varying vec3 vLN; varying vec2 vU; varying float vA; varying flat int vR;
uniform vec3 uSun = vec3(.5, .8, .4); uniform vec3 uSunC = vec3(1.6); uniform vec3 uSky = vec3(.5); uniform vec3 uGnd = vec3(.2); uniform vec3 uFogC = vec3(.5); uniform float uFog = .002;
vec3 shade(vec3 c,vec3 n,vec3 p,float gloss,vec3 uEye){ vec3 v=normalize(uEye-p); float d=max(0.,dot(n,uSun)*.85+.15); vec3 a=mix(uGnd,uSky,n.y*.5+.5);
 float r=pow(1.-max(0.,dot(n,v)),3.)*.28; float s=pow(max(0.,dot(n,normalize(uSun+v))),42.)*gloss; return c*(a+uSunC*d)+uSunC*(s+r*c*.8+r*.05); }
vec3 outc(vec3 c,vec3 p,vec3 uEye){ float f=1.-exp(-length(p-uEye)*uFog); c=mix(c,uFogC,f); c=c*(1.+c*.12)/(1.+c*.62)*1.28; c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,1.09),vec3(0.)); vec3 g_=pow(c,vec3(.4545)); g_=mix(g_,g_*g_*(3.-2.*min(g_,vec3(1.))),.3); return g_*g_; }
float sq(float x){ return x*x; }
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float ns(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1.,0.)),f.x),mix(h21(i+vec2(0.,1.)),h21(i+vec2(1.,1.)),f.x),f.y); }
void vertex(){ vR=int(CUSTOM0.w+.01); vA=fract(CUSTOM0.w)*1.02;
 { vec3 l=CUSTOM0.xyz; float b=p_ex.z; // بنية الجسم وملامح الوش
 if(vR==0||vR==1||vR==4) VERTEX+=NORMAL*b*.006; else if(vR==2) VERTEX+=NORMAL*b*(.004+.007*smoothstep(.12,.36,l.y)); else if(vR==5) VERTEX+=NORMAL*b*.004;
 if(vR==8){ float low=(1.0-smoothstep(.535,.605,l.y)); VERTEX+=NORMAL*(p_fc.x*.0055*low*smoothstep(.0,.05,abs(l.x))+p_fc.y*.0045*exp(-sq((l.y-.62)/.022))*smoothstep(.025,.06,abs(l.x))+p_fc.z*.0042*exp(-sq(l.x/.016)-sq((l.y-.628)/.02))*step(.1,l.z)+p_fc.w*.005*(1.0-smoothstep(.515,.555,l.y))*step(.06,l.z)); } }
 if(vR==0||vR==7){ if(p_sh.w>.5||(p_ex.x>.5&&vR==0)) VERTEX+=NORMAL*(vR==0?.007:.006); }
 if(vR==2||vR==4){ float h=vR==2?(1.0-smoothstep(-.08,.2,CUSTOM0.y))+.6*smoothstep(.08,.17,UV.x)*UV.y:(1.0-smoothstep(-.28,-.08,CUSTOM0.y))*.8; float s=length(p_v.xz); vec3 f=-p_v.xyz*.0035; f+=normalize(NORMAL+1e-4)*sin(TIME*11.0+CUSTOM1.x*24.0+CUSTOM1.y*17.0+p_v.w)*.0011*s; VERTEX+=f*h; }
 vP=VERTEX; vN=NORMAL; vL=CUSTOM0.xyz; vLN=vec3(0.,0.,CUSTOM1.z); vLN.x=CUSTOM1.w; vLN.y=CUSTOM1.x; vU=UV; if(vR==4) VERTEX+=normalize(VERTEX-CAMERA_POSITION_WORLD)*.05*smoothstep(.03,.1,CUSTOM1.y); }
void fragment(){ vec3 uEye=CAMERA_POSITION_WORLD;  vec3 n=normalize(vN),L=vL,c; if(FRONT_FACING) n=-n; float g=.1,sk=0.0,hm=1.0,ao=vA,dist=length(uEye-vP); int k=vR; vec4 c1=p_c1,c2=p_c2,sh=p_sh; bool gk=sh.w>.5; bool slv=gk||p_ex.x>.5;
 if(k==2||k==4||(k==0&&slv)){ float fa=(1.0-smoothstep(5.0,24.0,dist)); if(fa>0.0){ vec3 T=normalize(cross(vec3(0.0,1.0,.001),n)),B=cross(n,T); float s=sign(L.x),e=.1; vec2 q=k==2?vec2(L.x*11.0+L.z*7.0-L.y*5.0*s,L.y*6.0+abs(L.x)*9.0+c1.r*9.0):vec2(L.x*17.0+L.z*13.0,L.y*7.0+c1.g*9.0); float h=ns(q)+.4*ns(q*2.3); vec2 d=vec2(ns(q+vec2(e,0.0))+.4*ns((q+vec2(e,0.0))*2.3)-h,ns(q+vec2(0.0,e))+.4*ns((q+vec2(0.0,e))*2.3)-h)/e; n=normalize(n-(T*d.x+B*d.y)*(k==2?.13:.12)*fa); } }
 if(k==2||(k==0&&slv)){ float m=0.0,pt=c1.w; vec2 q=L.xy; bool sl=vU.y>.5; float cuff=step(k==0?9.:.155,vU.x)*step(.5,vU.y); if(k==0){ q=vec2(.0,.2); cuff=step(.5,abs(L.x)); }
  if(pt<.5) m=0.0; else if(pt<1.5) m=step(0.0,sin(q.x*46.0+1.57)); else if(pt<2.5) m=step(0.0,sin(q.y*38.0)); else if(pt<3.5) m=sl?0.:step(abs(q.x*.95-(q.y-.25)),.06); else if(pt<4.5) m=step(0.0,q.x); else if(pt<5.5) m=step(abs(q.y-.31),.05); else if(pt<6.5) m=step(.86,sin(q.x*120.0+1.57)); else if(pt<7.5) m=mod(floor(q.x*14.0+50.0)+floor(q.y*14.0+50.0),2.0); else if(pt<8.5) m=sl?1.:(1.0-smoothstep(.0,.45,q.y)); else if(pt<9.5) m=sl?0.:step(abs(q.x-(abs(fract(q.y*5.0)-.5)*.16-.04)),.035); else m=step(.52,ns(q*17.0+3.0));
  c=mix(c1.rgb,c2.rgb,max(m,cuff)); vec3 cc=(L-vec3(0.0,.5356,.0256))/vec3(.083,.062,.084); if(k==2&&dot(cc,cc)<1.5) c=c2.rgb;
  float num=c2.w; vec3 nc=p_nc.rgb; if(k==2&&num>.5&&vLN.z<-.25&&!sl){ vec2 u=vec2(-L.x/.23+.5,(L.y-.15)/.25); if(u.x>0.&&u.x<1.&&u.y>0.&&u.y<1.0){ float nm=floor(num+.5); vec2 cell=vec2(mod(nm,10.0),floor(nm/10.0)); float a=texture(uNum,(cell+vec2(u.x,1.0-u.y))/10.0).r,ol=0.0; for(int i=0;i<8;i++){ float an=float(i)*.785; ol=max(ol,texture(uNum,(cell+clamp(vec2(u.x,1.0-u.y)+vec2(cos(an),sin(an))*.055,0.0,1.0))/10.0).r); } if(pt>.5) c=mix(c,vec3(dot(nc,vec3(.33))>.4?.01:.85),smoothstep(.3,.6,ol)); c=mix(c,nc,smoothstep(.35,.6,a)); } }
  if(k==2&&num>.5&&vLN.z>.3){ vec2 e=vec2(L.x-.075,L.y-.395); float s=max(abs(e.x)-.021,abs(e.y)-.024+max(0.0,-e.y)*abs(e.x)*14.0); if(s<0.0) c=s>-.005?vec3(.85):vec3(dot(c1.rgb,vec3(.33))>.3?.05:.0)+c2.rgb*.8*step(0.0,e.x)+nc*.6*step(e.x,0.0); }
  c*=.95+.08*ns(L.xy*vec2(26.0,9.0)); g=.05;
  if(k==2&&p_ex.w>.5&&sl&&L.x>0.0&&vU.x<.12&&vU.x>.075) c=mix(vec3(.9,.72,.05),vec3(.04),step(.4,fract(vU.y*7.0))*step(abs(vU.x-.0975),.008));
  if(uQ>1.5&&dist<14.0){ float wv=sin(L.x*900.0)*sin(L.y*900.0); c*=1.0+.05*wv*(1.0-smoothstep(2.0,9.0,dist)); g+=.05; } }
 else if(k==0||k==1){ c=p_sk.rgb; sk=1.0; g=.15; c*=.96+.08*ns(L.xy*40.0);
  if(k==0&&p_ex.y>.5&&L.x*p_ex.y>0.0&&dist<26.0){ vec2 w=vec2(abs(L.x)*34.0,atan(L.y-.25,L.z-.1)*3.2); float t1=abs(sin(w.x*1.1+2.2*ns(w*.8))-sin(w.y*1.7+3.0*ns(w*.6+4.0))); float t2=ns(w*1.6+9.0); c=mix(c,c*vec3(.2,.24,.3),((1.0-smoothstep(.16,.34,t1))*.8+.45*smoothstep(.62,.7,t2))*(1.0-smoothstep(14.0,26.0,dist))); } }
 else if(k==7){ if(gk){ c=p_gl.rgb; if(L.y>-.012) c*=.25; g=.12; } else { c=p_sk.rgb; sk=1.0; g=.14; c*=mix(vec3(1.0),vec3(1.06,.84,.78),(1.0-smoothstep(-.12,-.07,L.y))*.5); } }
 else if(k==4){ c=sh.rgb; if(abs(atan(L.x,L.z))>1.35&&abs(atan(L.x,L.z))<1.75) c=c2.rgb; g=.06; }
 else if(k==5){ c=p_so.rgb; if(L.y>-.135) c=p_gd.rgb; c*=.92+.08*sin(atan(L.x,L.z)*70.0); g=.04; }
 else if(k==6){ vec3 a=p_bt.rgb,b=p_b2.rgb; c=L.y<-.034?b:a; if(abs(L.y-.004-L.z*.12)<.008&&L.z<.08&&L.z>-.04&&abs(vLN.x)>.5) c=b; if(abs(vLN.x)<.75&&abs(L.x-.004)<.017&&L.z>.03&&L.z<.115&&vLN.y>.2&&fract(L.z*70.0)<.42) c=b; g=.5; }
 else if(k==9){ float r=length(vU); vec4 hc=p_hc; float lt=step(.5,fract(hc.w*7.3)); c=r<.2?vec3(.004):r<.43?mix(vec3(.05,.025,.012),mix(vec3(.17,.08,.03),vec3(.12,.2,.2),lt*step(.3,dot(p_sk.rgb,vec3(.4)))),smoothstep(.2,.42,r)):vec3(.62,.58,.55)*(1.0-.25*smoothstep(.5,1.0,r)); if(r>.39&&r<.45) c*=.5; c*=.5+.5*(1.0-smoothstep(-.15,.5,vU.y)); if(length(vU-vec2(.1,.16))<.07) c=vec3(1.6); g=.7; ao=1.0; }
 else if(k==10){ float m=texture(uFace,vec2(vU.x,vU.y*.5+.5)).g; float st=ns(vec2(vU.x*260.0,vU.y*34.0+ns(vU*40.0)*3.0)); if(m+mix(.9,.3,smoothstep(1.2,3.5,dist))*(ns(vec2(vU.x*620.0,vU.y*46.0))-.5)<.45) discard; c=p_hc.rgb*(.5+.95*st); g=.12+.3*st; }
 else { vec3 A=texture(uFace,vec2(vU.x,vU.y*.5)).rgb,B=texture(uFace,vec2(vU.x,vU.y*.5+.5)).rgb,hc=p_hc.rgb; vec4 so=p_so,s=p_sk; sk=1.0; g=.17; c=s.rgb*A.r; c=mix(c,c*vec3(1.12,.82,.78),B.b*.7); c=mix(c,s.rgb*A.r*vec3(.86,.5,.48),A.g*.8); c=mix(c,hc*.8,A.b*.9); float gr=.75+.5*h21(floor(vU*vec2(900.0,420.0)));
  c=mix(c,hc*.7,clamp(B.r*(so.w<.5?.1:so.w<1.5?.86:so.w<2.5?.86*(1.0-smoothstep(.022,.034,abs(L.x))):.42)*gr,0.0,.92)); c=mix(c,hc*.75,clamp(B.g*(s.w<.5?.72:.9)*gr,0.0,.95)); ao=1.0; hm=1.0-clamp(B.g*1.4,0.0,1.0); }

 if(uQ>1.5&&k==8&&dist<9.0){ float e=.0016; vec2 f0=vec2(vU.x,vU.y*.5); float h0=texture(uFace,f0).r+.10*ns(vU*vec2(700.0,330.0)); float hx=texture(uFace,f0+vec2(e,0.0)).r+.10*ns((vU+vec2(e,0.0))*vec2(700.0,330.0)),hy=texture(uFace,f0+vec2(0.0,e)).r+.10*ns((vU+vec2(0.0,e*2.0))*vec2(700.0,330.0)); vec3 T=normalize(cross(vec3(0.0,1.0,.001),n)),Bb=cross(n,T); n=normalize(n-(T*clamp(h0-hx,-.09,.09)+Bb*clamp(hy-h0,-.09,.09))*1.5*(1.0-smoothstep(3.0,9.0,dist))); g+=.10; }
 vec3 lit=shade(c,n,vP,g*ao*(.15+.85*hm),uEye)*(.32+.68*ao);
 if(uQ>1.5){ vec3 v=normalize(uEye-vP); float rim=pow(1.0-max(0.0,dot(n,v)),4.0)*hm; if(k==10||k==9){ rim*=.15; g*=.3; } g*=hm; sk*=hm; if(uNight>.5){ vec3 l2=normalize(vec3(-.62,.62,-.48)),l3=normalize(vec3(.66,.6,-.45)); float d2=max(0.0,dot(n,l2)),d3=max(0.0,dot(n,l3)); lit+=c*vec3(.50,.56,.68)*(d2+d3*.8)*ao*.42; lit+=vec3(.75,.85,1.0)*(pow(max(0.0,dot(n,normalize(l2+v))),38.0)+pow(max(0.0,dot(n,normalize(l3+v))),38.0))*(g*.9+sk*.10)*ao; lit+=rim*vec3(.30,.36,.46)*(d2+d3+.15)*ao; lit*=.84; } else lit+=rim*uSky*.16*ao;
  if(sk>.5){ float sw=step(.55,ns(L.xy*vec2(120.0,90.0)+L.z*60.0)); lit+=uSunC*pow(max(0.0,dot(n,normalize(uSun+v))),70.0)*.12*(.5+sw)*ao*(k==8?1.0-smoothstep(.70,.725,L.y):1.0); } } if(sk>.5) lit+=c*vec3(.34,.09,.04)*uSunC*pow(clamp(1.0-abs(dot(n,uSun)),0.0,1.0),2.0)*.5*ao; { vec3 q_=outc(lit,vP,uEye); ALBEDO=OUTPUT_IS_SRGB?pow(max(q_,vec3(0.0)),vec3(1.0/2.2)):q_; } }"""
const SHADOW = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never, world_vertex_coords;
stencil_mode read, write, compare_not_equal, 1;
uniform vec3 uSh = vec3(.5, .8, .4); uniform float uA = .45;
void vertex(){ VERTEX-=uSh*(max(VERTEX.y,0.0)/uSh.y); VERTEX.y=.02; }
void fragment(){ ALBEDO=vec3(0.0,.0003,.0002); ALPHA=uA; }"""
const FIELD = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float uNight = 0.0; varying vec3 vP;
uniform vec3 uSun = vec3(.5, .8, .4); uniform vec3 uSunC = vec3(1.6); uniform vec3 uSky = vec3(.5); uniform vec3 uGnd = vec3(.2); uniform vec3 uFogC = vec3(.5); uniform float uFog = .002;
vec3 shade(vec3 c,vec3 n,vec3 p,float gloss,vec3 uEye){ vec3 v=normalize(uEye-p); float d=max(0.,dot(n,uSun)*.85+.15); vec3 a=mix(uGnd,uSky,n.y*.5+.5);
 float r=pow(1.-max(0.,dot(n,v)),3.)*.28; float s=pow(max(0.,dot(n,normalize(uSun+v))),42.)*gloss; return c*(a+uSunC*d)+uSunC*(s+r*c*.8+r*.05); }
vec3 outc(vec3 c,vec3 p,vec3 uEye){ float f=1.-exp(-length(p-uEye)*uFog); c=mix(c,uFogC,f); c=c*(1.+c*.12)/(1.+c*.62)*1.28; c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,1.09),vec3(0.)); vec3 g_=pow(c,vec3(.4545)); g_=mix(g_,g_*g_*(3.-2.*min(g_,vec3(1.))),.3); return g_*g_; }
float sq(float x){ return x*x; }
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float ns(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1.,0.)),f.x),mix(h21(i+vec2(0.,1.)),h21(i+vec2(1.,1.)),f.x),f.y); }
uniform float uQ = 1.0; uniform float uWet = 0.0; uniform float uPat = 0.0;
void vertex(){ vP=VERTEX; }
float ln(float d){ float w=fwidth(d)*.8+.004; return 1.0-smoothstep(.06-w*.2,.06+w,abs(d)); }
float box(vec2 p,vec2 h){ vec2 d=abs(p)-h; return max(d.x,d.y); }
void fragment(){ vec3 uEye=CAMERA_POSITION_WORLD; vec2 p=vP.xz,a=abs(p); float s=step(0.0,sin(p.x*3.14159/5.25)); float s2=step(0.0,sin(p.y*3.14159/5.67)); vec3 g=mix(vec3(.030,.118,.020),vec3(.050,.175,.030),s); g*=uPat>.5&&uPat<1.5?.84+.32*s2:.95+.1*s2; if(uPat>1.5) g=mix(vec3(.030,.118,.020),vec3(.050,.175,.030),step(0.0,sin(length(p)*3.14159/5.0)));
 float px=max(fwidth(p.x),fwidth(p.y)); float n=ns(p*14.0)*.6+ns(p*37.0)*.4; g*=mix(.72+.56*n,1.0,smoothstep(.02,.25,px)); g*=.9+.2*ns(p*.35);

 if(uQ>1.5){ vec3 vd=normalize(uEye-vP); float dst=length(uEye-vP); // اتجاه النجيلة بيلمع حسب زاوية الكاميرا، وتفاصيل الورق من قريب
  float dirs=uPat>1.5?1.0:(s*2.0-1.0); float sheen=.5+.5*dot(normalize(vd.xz+1e-4),vec2(dirs,0.0)); g*=.84+.20*sheen*(1.0-smoothstep(.1,.75,vd.y));
  float nr=(1.0-smoothstep(4.0,22.0,dst)); if(nr>0.0){ vec2 bq=p*vec2(95.0,34.0)+vec2(ns(p*9.0)*5.0,0.0); float bl=ns(bq)*.6+ns(bq*2.3+7.0)*.4; g*=mix(1.0,.45+1.15*bl,nr); g+=vec3(.012,.026,.002)*smoothstep(.66,.9,bl)*nr; }
  float wear=exp(-sq((a.x-50.6)/1.7)-sq(p.y/2.6))+.5*exp(-sq((a.x-41.5)/.7)-sq(p.y/.7))+.35*exp(-dot(p,p)/1.2); g=mix(g,vec3(.115,.105,.045)*(.7+.6*n),clamp(wear*(.35+.6*ns(p*5.0)),0.0,.62)); g*=.94+.12*ns(p*1.7+3.0); }
 float L=0.0; if(a.x<52.62&&a.y<34.12){ L=max(L,max(ln(a.x-52.5),ln(a.y-34.0))); L=max(L,ln(p.x)); float r=length(p); L=max(L,ln(r-9.15)); L=max(L,1.0-smoothstep(.16,.2+px,r));
  vec2 q=vec2(52.5-a.x,a.y); L=max(L,ln(box(q,vec2(16.5,20.16)))); L=max(L,ln(box(q,vec2(5.5,9.16)))); vec2 k=q-vec2(11.0,0.0); L=max(L,1.0-smoothstep(.14,.18+px,length(k))); if(q.x>16.5) L=max(L,ln(length(k)-9.15)); L=max(L,ln(length(q-vec2(0.0,34.0))-1.0)); }
 g=mix(g,vec3(.82,.86,.8),L*.9); if(a.x>57.||a.y>38.5) g=vec3(.10,.115,.12)*(.9+.2*ns(p*3.0));
 float li=uNight>.5?1.12-.42*smoothstep(16.0,62.0,length(p*vec2(.8,1.0))):1.0; g*=1.0-.3*uWet; float pud=uWet*smoothstep(.5,.8,ns(p*.45)); vec3 c=shade(g*li,normalize(vec3((ns(p*3.0+TIME*.6)-.5)*.12*uWet,1.0,(ns(p*3.0-TIME*.5)-.5)*.12*uWet)),vP,.05*uWet+.55*pud,uEye); c=mix(c,uSky*(uNight>.5?.5:1.0),pud*.22); { vec3 q_=outc(c,vP,uEye); ALBEDO=OUTPUT_IS_SRGB?pow(max(q_,vec3(0.0)),vec3(1.0/2.2)):q_; } }"""
const WORLD = """shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform vec3 uC1; uniform vec3 uC2; uniform vec3 uC3; uniform float uExc = 0.0; uniform float uNight = 0.0; uniform float uLow = 0.0; uniform float uQ = 1.0; uniform float uTop = 99.0; uniform sampler2D uAds : filter_linear_mipmap, repeat_enable; varying vec3 vP; varying vec3 vU; varying vec3 vN;
uniform vec3 uSun = vec3(.5, .8, .4); uniform vec3 uSunC = vec3(1.6); uniform vec3 uSky = vec3(.5); uniform vec3 uGnd = vec3(.2); uniform vec3 uFogC = vec3(.5); uniform float uFog = .002;
vec3 shade(vec3 c,vec3 n,vec3 p,float gloss,vec3 uEye){ vec3 v=normalize(uEye-p); float d=max(0.,dot(n,uSun)*.85+.15); vec3 a=mix(uGnd,uSky,n.y*.5+.5);
 float r=pow(1.-max(0.,dot(n,v)),3.)*.28; float s=pow(max(0.,dot(n,normalize(uSun+v))),42.)*gloss; return c*(a+uSunC*d)+uSunC*(s+r*c*.8+r*.05); }
vec3 outc(vec3 c,vec3 p,vec3 uEye){ float f=1.-exp(-length(p-uEye)*uFog); c=mix(c,uFogC,f); c=c*(1.+c*.12)/(1.+c*.62)*1.28; c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,1.09),vec3(0.)); vec3 g_=pow(c,vec3(.4545)); g_=mix(g_,g_*g_*(3.-2.*min(g_,vec3(1.))),.3); return g_*g_; }
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float ns(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1.,0.)),f.x),mix(h21(i+vec2(0.,1.)),h21(i+vec2(1.,1.)),f.x),f.y); }
float f_(vec2 q){ return fract(q.y); }
void vertex(){ vP=VERTEX; vU=CUSTOM0.xyz; vN=NORMAL; }
void fragment(){ if(vP.y>uTop) discard; vec3 uEye=CAMERA_POSITION_WORLD; int k=int(vU.z+.5); vec3 c; vec3 n=normalize(vN);
 if(k==0){ vec2 u=vU.xy; vec2 cs=vec2(.52,.80); vec2 id=floor(u/cs); id.x+=0.0; float ais=step(.94,fract(u.x/17.0)); float px=fwidth(u.x)+fwidth(u.y)*.5; float h=h21(id),h2=h21(id+7.7),h3=h21(id+31.0);
  float blk=h21(floor(vec2(u.x/17.0,u.y/6.0))+3.0); float wav=.5+.5*sin(TIME*2.1+u.x*.11+blk*6.0); float mv=clamp(uExc*1.25-blk*.35+.1,0.0,1.0);
  float j=abs(sin(TIME*(5.6+h*1.6)+h*2.0+u.x*.15))*.2*mv*step(.2,h2)+.02*sin(TIME*1.3+h*40.0); float sw=sin(TIME*(1.1+h)+h2*9.0)*.035*(1.0+2.0*mv);
  vec2 f=fract(u/cs)-vec2(.5,.0)-vec2((h-.5)*.16+sw*f_(u/cs),j); bool end_=abs(vP.x)>abs(vP.z)*1.45; float st_=end_?mod(floor(u.x/5.6),2.0):-1.0;
  vec3 tc=h2<.5?uC1:h2<.68?uC2:h2<.8?vec3(.62,.62,.58):h2<.9?vec3(.06,.07,.09):uC3; if(st_>=0.0&&h2<.9) tc=st_>.5?uC1:uC2; tc*=.42+.42*h3; tc*=.62+.5*smoothstep(.0,.5,f.y)+.1*smoothstep(-.3,.3,f.x);
  vec3 sk=mix(vec3(.55,.33,.21),vec3(.17,.085,.05),h); vec3 hr=mix(vec3(.012,.009,.008),vec3(.09,.05,.025),step(.75,h3));
  float bw=.40-.20*smoothstep(.34,.52,f.y)-.06*step(f.y,.12); float bd=(1.0-smoothstep(-.03,.03,max(abs(f.x)-bw,f.y-.54))); vec2 hq=(f-vec2(0.0,.70))*vec2(.56,.80); float hd=(1.0-smoothstep(.125,.15,length(hq))); float ht=hd*step(.01,hq.y+hq.x*hq.x*2.0-.02);
  vec3 seat=mix(uC1*.12,vec3(.018),.6); vec3 cc=seat; if(h3>.04){ cc=mix(cc,tc,bd); float up=step(1.0-mv*.8,h21(id+55.0)); float ar=up*step(abs(abs(f.x)-.33-.05*sin(TIME*6.0+h*9.0)),.055)*step(.3,f.y)*step(f.y,.98); cc=mix(cc,mix(tc,sk,step(.6,f.y)),ar); cc=mix(cc,sk,hd); cc=mix(cc,hr,ht); if(h>.86&&up>.5){ cc=mix(cc,h2<.5?uC2:uC1,step(abs(f.y-.93),.055)*step(abs(f.x),.48)); } }
  vec3 bs=st_>=0.0?(st_>.5?uC1:uC2):uC1*.58+uC2*.22; vec3 av=mix(bs,vec3(.2),.34)*(.34+.55*h3)*(1.0+mv*.3*wav); c=uLow>.5?av*(.75+.5*step(.4,h)):mix(cc,av,uQ>1.5?smoothstep(.55,1.5,px):smoothstep(.3,.9,px)); if(ais>.5) c=vec3(.22,.22,.215)*(.8+.2*step(.5,fract(u.y/cs.y))); c*=mix(1.0,.5,smoothstep(2.0,26.0,u.y)); if(uQ>1.5){ c*=.82+.36*ns(vec2(u.x*.16,u.y*.22)); c*=1.0-.35*(1.0-smoothstep(.0,.16,fract(u.y/cs.y)))*(1.0-smoothstep(.2,.8,px)); } c=c*(uNight>.5?vec3(.7,.74,.84):vec3(.98)); if(uNight>.5&&h21(id+floor(TIME*1.7))>.9985-.002*uExc&&length(hq)<.13) c=vec3(6.0); }
 else if(k==1){ c=shade(vec3(.23,.24,.26),n,vP,.02,uEye); }
 else if(k==2){ vec2 t=vec2(fract(vU.x-TIME*.012),vU.y); c=pow(texture(uAds,t).rgb,vec3(2.2))*(uNight>.5?1.35:1.0); }
 else if(k==3){ c=shade(vec3(.5,.52,.54),n,vP,.05,uEye)*(uNight>.5?.35:.85); }
 else if(k==4){ c=uNight>.5?vec3(6.0):vec3(1.1); }
 else { c=uC1*(.7+.3*step(.5,fract(vU.x*.15))); c=shade(c,n,vP,.0,uEye); }
 { vec3 q_=outc(c,vP,uEye); ALBEDO=OUTPUT_IS_SRGB?pow(max(q_,vec3(0.0)),vec3(1.0/2.2)):q_; } }"""
const NET = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
uniform vec4 uHit = vec4(0.0);
void vertex(){ float d=length(VERTEX-uHit.xyz); VERTEX+=NORMAL*uHit.w*exp(-d*d*.55)*CUSTOM0.z; UV=CUSTOM0.xy; }
void fragment(){ vec2 g=UV/.13; vec2 w=fwidth(g); vec2 l=smoothstep(w*1.1+.05,vec2(0.0),min(fract(g),1.0-fract(g))); float a=max(l.x,l.y); a=mix(a,.32,smoothstep(.3,1.1,max(w.x,w.y))); ALBEDO=vec3(.85); ALPHA=a*.72; }"""
const OBJ = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, world_vertex_coords;
uniform vec3 uA = vec3(.85); uniform vec3 uB = vec3(.02); uniform int uK = 0; varying vec3 vP; varying vec3 vN; varying vec3 vL;
uniform vec3 uSun = vec3(.5, .8, .4); uniform vec3 uSunC = vec3(1.6); uniform vec3 uSky = vec3(.5); uniform vec3 uGnd = vec3(.2); uniform vec3 uFogC = vec3(.5); uniform float uFog = .002;
vec3 shade(vec3 c,vec3 n,vec3 p,float gloss,vec3 uEye){ vec3 v=normalize(uEye-p); float d=max(0.,dot(n,uSun)*.85+.15); vec3 a=mix(uGnd,uSky,n.y*.5+.5);
 float r=pow(1.-max(0.,dot(n,v)),3.)*.28; float s=pow(max(0.,dot(n,normalize(uSun+v))),42.)*gloss; return c*(a+uSunC*d)+uSunC*(s+r*c*.8+r*.05); }
vec3 outc(vec3 c,vec3 p,vec3 uEye){ float f=1.-exp(-length(p-uEye)*uFog); c=mix(c,uFogC,f); c=c*(1.+c*.12)/(1.+c*.62)*1.28; c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,1.09),vec3(0.)); vec3 g_=pow(c,vec3(.4545)); g_=mix(g_,g_*g_*(3.-2.*min(g_,vec3(1.))),.3); return g_*g_; }
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float ns(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h21(i),h21(i+vec2(1.,0.)),f.x),mix(h21(i+vec2(0.,1.)),h21(i+vec2(1.,1.)),f.x),f.y); }
void vertex(){ vL=(inverse(MODEL_MATRIX)*vec4(VERTEX,1.0)).xyz; vP=VERTEX; vN=NORMAL; }
void fragment(){ vec3 n=normalize(vN), c=uA; float g=.08; if(uK==5){ vec3 s=abs(normalize(vL)); float t=1.618; float m=max(max(dot(s,normalize(vec3(0.0,1.0,t))),dot(s,normalize(vec3(1.0,t,0.0)))),dot(s,normalize(vec3(t,0.0,1.0)))); c=mix(uA,uB,smoothstep(.925,.935,m)); c*=.8+.2*smoothstep(.0,.02,abs(m-.865)); g=.35; } else if(uK==11){ g=1.6; c*=1.2; } { vec3 q_=uK==1?uA:outc(shade(c,n,vP,g,CAMERA_POSITION_WORLD),vP,CAMERA_POSITION_WORLD); ALBEDO=OUTPUT_IS_SRGB?pow(max(q_,vec3(0.0)),vec3(1.0/2.2)):q_; } }"""
const SKY = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, world_vertex_coords;
uniform vec3 uZ; uniform vec3 uHz; uniform float uNight = 0.0; varying vec3 vP; float h(vec2 p){ return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5); }
void vertex(){ vP=VERTEX; }
void fragment(){ vec3 d=normalize(vP-CAMERA_POSITION_WORLD); float t=clamp(d.y*1.7,0.0,1.0); vec3 c=mix(uHz,uZ,pow(t,.55)); if(uNight>.5){ vec2 q=floor(d.xz/(d.y+.3)*190.0); c+=step(.9975,h(q))*.5*t; } else { vec2 q=d.xz/(d.y+.12); float s=sin(q.x*1.3+sin(q.y*.9)*1.6)*sin(q.y*1.1+q.x*.4); c=mix(c,vec3(1.0),smoothstep(.35,1.0,s)*.35*t); } { vec3 q_=c; ALBEDO=OUTPUT_IS_SRGB?pow(max(q_,vec3(0.0)),vec3(1.0/2.2)):q_; } }"""

const FLAG = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float uExc = 0.0; uniform float uNight = 0.0; varying vec4 vC; varying vec2 vQ; varying float vS;
void vertex(){ vQ=UV; vC=INSTANCE_CUSTOM; float p=COLOR.a*40.0; float w=UV.x; float t=TIME*(3.0+uExc*3.5)+p; float a=w*(.16+.2*uExc); VERTEX.z+=sin(t-w*5.0)*a; VERTEX.y+=cos(t*.5+p)*.25*w*(1.0+uExc)-w*.15; VERTEX.x-=w*.12*(1.0+sin(t*.5)); vS=cos(t-w*5.0)*.25; float s=sin(TIME*(1.2+uExc)+p)*(.12+.2*uExc); mat2 r=mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s))); VERTEX.xy=r*(VERTEX.xy+vec2(0.0,1.6))-vec2(0.0,1.6); }
void fragment(){ int k=int(vC.a*8.0+.5); vec3 a=COLOR.rgb, b=vC.rgb; float m=k==0?step(.5,vQ.y):k==1?step(.33,vQ.x)*step(vQ.x,.66):k==2?step(length((vQ-.5)*vec2(1.5,1.0)),.28):step(abs(vQ.x-vQ.y),.16); vec3 c=mix(a,b,m)*(.8+vS)*(uNight>.5?.85:1.0); ALBEDO=OUTPUT_IS_SRGB?pow(c,vec3(1.0/2.2)):c; }"""
const GLOW = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never, fog_disabled;
uniform vec3 uCol = vec3(.8,.9,1.0); uniform float uPow = 1.0;
void vertex(){ vec3 c=(MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; float s=length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX=VIEW_MATRIX; VERTEX=c+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*s; }
void fragment(){ vec2 q=UV*2.0-1.0; float r=length(q); float g=pow(max(0.0,1.0-r),3.2)+.35*pow(max(0.0,1.0-abs(q.y)*14.0),2.0)*pow(max(0.0,1.0-abs(q.x)),2.0); ALBEDO=uCol*g*uPow; }"""
const PUFF = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 uC = vec3(.6);
void vertex(){ float s=length(MODEL_MATRIX[0].xyz); vec3 c=(MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; MODELVIEW_MATRIX=VIEW_MATRIX; VERTEX=c+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*s; }
void fragment(){ vec2 q=UV*2.0-1.0; float a=(1.0-smoothstep(.1,1.0,length(q))); vec3 c=uC*(1.15-.35*UV.y)+.05; ALBEDO=OUTPUT_IS_SRGB?pow(c,vec3(1.0/2.2)):c; ALPHA=a*a*COLOR.a*.42; }"""
const BLOCK = """shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float uNight = 0.0; uniform vec3 uFogC = vec3(.5); varying vec3 vL; varying vec3 vN; varying float vS; varying vec4 vC;
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void vertex(){ vec3 sc=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)); vL=VERTEX*sc; vN=NORMAL; vC=COLOR; vS=float(INSTANCE_ID); }
void fragment(){ vec2 u=vec2(abs(vN.x)>.5?vL.z:vL.x,vL.y); vec2 c=floor(u/vec2(2.6,3.0)); vec2 f=fract(u/vec2(2.6,3.0)); float w=step(.28,f.x)*step(f.x,.72)*step(.25,f.y)*step(f.y,.75)*step(abs(normalize(vN).y),.5); float on=step(.62,h21(c+vS*3.7)); vec3 wall=vC.rgb*(.75+.25*step(.04,f.y)); vec3 col=mix(wall*(uNight>.5?.10:.8),uNight>.5?mix(vec3(.015,.02,.03),vec3(1.0,.72,.36),on):vec3(.12,.17,.22),w); col=mix(col,uFogC,uNight>.5?.12:.3); ALBEDO=OUTPUT_IS_SRGB?pow(max(col,vec3(0.0)),vec3(1.0/2.2)):col; }"""

const BEAM = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never, fog_disabled;
varying vec3 vN; varying vec3 vW;
void vertex(){ vN=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz); vW=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec3 v=normalize(CAMERA_POSITION_WORLD-vW); float e=pow(abs(dot(normalize(vN),v)),2.2); float f=pow(clamp(1.0-UV.y,0.0,1.0),1.6); ALBEDO=vec3(.62,.74,.95)*e*f*.085*smoothstep(1.0,14.0,length(CAMERA_POSITION_WORLD-vW)); }"""
const GRASS = """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 uSunC = vec3(1.6); uniform vec3 uSky = vec3(.5); uniform float uWet = 0.0; varying vec3 vP; varying float vH; varying float vS;
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void vertex(){ vec3 c=(MODEL_MATRIX*vec4(0.0,0.0,0.0,1.0)).xyz; vH=UV.y; vS=h21(c.xz); VERTEX.x+=sin(TIME*1.7+c.x*2.0+c.z)*.004*vH; vP=c; }
void fragment(){ vec2 p=vP.xz,a=abs(p); if(a.x>54.0||a.y>35.5) discard; float s=step(0.0,sin(p.x*3.14159/5.25)); vec3 g=mix(vec3(.030,.118,.020),vec3(.050,.175,.030),s)*(.75+.5*vS); vec2 q=vec2(52.5-a.x,a.y);
 float l=min(min(abs(a.x-52.5),abs(a.y-34.0)),min(abs(p.x),abs(length(p)-9.15))); if(q.x<17.0&&q.y<20.7) l=min(l,min(abs(q.x-16.5),abs(q.y-20.16))); if(q.x<6.0&&q.y<9.7) l=min(l,min(abs(q.x-5.5),abs(q.y-9.16))); if(l<.07) g=vec3(.78,.82,.74);
 vec3 c=g*(uSky*.62+uSunC*.82)*(.35+.85*vH); c=c*(1.+c*.12)/(1.+c*.62)*1.28; c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,1.09),vec3(0.)); vec3 g_=pow(c,vec3(.4545)); g_=mix(g_,g_*g_*(3.-2.*min(g_,vec3(1.))),.3); c=g_*g_; ALBEDO=OUTPUT_IS_SRGB?pow(max(c,vec3(0.0)),vec3(1.0/2.2)):c; }"""
const POST = """shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable; uniform float uBloom = .4; uniform float uSharp = .14;
void fragment(){ vec2 u=SCREEN_UV; vec3 c=textureLod(scr,u,0.0).rgb; vec3 n=textureLod(scr,u,1.0).rgb; c=max(c+(c-n)*uSharp,vec3(0.0));
 vec3 b=vec3(0.0); for(int i=0;i<3;i++){ vec3 m=textureLod(scr,u,2.5+1.5*float(i)).rgb; float w=min(m.r,min(m.g,m.b))*.6+dot(m,vec3(.3,.4,.3))*.4; b+=m*smoothstep(.62,1.0,w); } c+=b*uBloom*(1.0-c);
 vec2 q=u-.5; c*=1.0-dot(q,q)*.38; float l=dot(c,vec3(.3,.59,.11)); float gr=smoothstep(.0,.35,c.g-max(c.r,c.b)); c=mix(vec3(l),c,1.04-.20*gr); c.r+=.03*gr*c.g; c*=1.0-.07*gr; c=mix(c,c*c*(3.0-2.0*min(c,vec3(1.0))),.14); COLOR=vec4(c,1.0); }"""
