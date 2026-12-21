//
//  JBDChoreo.m
//  JiboDancer — 程序化编舞
//

#import "JBDChoreo.h"
#import <math.h>
#import <string.h>
#define JBD_TAU (M_PI * 2.0)
static inline CGFloat jbdClamp(CGFloat v, CGFloat lo, CGFloat hi) { return v < lo ? lo : (v > hi ? hi : v); }
static inline CGFloat jbdNoise(double t, double seed) { double x=sin(t*12.9898+seed*78.233)*43758.5453; return (CGFloat)(x-floor(x))*2.0-1.0; }
JBDProportions JBDDefaultProportions(void){JBDProportions p;p.headR=.085;p.neck=.030;p.torso=.300;p.upperArm=.170;p.foreArm=.160;p.thigh=.240;p.shin=.230;p.hipHalf=.055;p.shoulderHalf=.090;return p;}
static JBDPose z(void){JBDPose p;memset(&p,0,sizeof(p));p.squash=1;return p;}
static JBDPose groove(double t,CGFloat b){JBDPose p=z();double h=t*b/60;CGFloat s1=sin(M_PI*h),s2=sin(JBD_TAU*h),c=cos(M_PI*h);p.rootY=.03*(.5-.5*c);p.squash=1-.055*(.5+.5*c);p.lean=.11*s1;p.spin=.04*s1;p.rootX=.055*s1;p.headNod=.16*s1+.06*s2;p.hipDrop=.22*(.5-.5*c);p.kneeOut=.28+.22*fabs(s1);p.armLA=-.88+.70*s2;p.armRA=.88+.70*s2;p.elbowL=-.50-.40*(.5+.5*s2);p.elbowR=.50+.40*(.5-.5*s2);p.footLiftL=.03*fmax(0,s2);p.footLiftR=.03*fmax(0,-s2);p.footShiftL=-.018*fmax(0,s2);p.footShiftR=.018*fmax(0,-s2);return p;}
static JBDPose robot(double t,CGFloat b){JBDPose p=z();double h=t*b/60;int s=floor(h*4),beat=floor(h);CGFloat g=(floor(h*2)%2==0)?1:-1,g4=(s%2==0)?1:-1,j=.004*sin(t*47);p.lean=.13*g+j;p.headNod=.28*g4;p.spin=.10*((beat%4)==3);p.rootX=.045*g;p.rootY=(s%2==0)?.012:0;p.squash=1-((s%4==0)?.05:0);p.hipDrop=(s%4==2)?.26:.06;p.kneeOut=(s%4==2)?.55:.18;switch(s%4){case 0:p.armLA=-1.62;p.armRA=.22;p.elbowL=-.1;p.elbowR=.95;break;case 1:p.armLA=-1.62;p.armRA=1.62;p.elbowL=-.1;p.elbowR=.1;break;case 2:p.armLA=-.22;p.armRA=1.62;p.elbowL=-.95;p.elbowR=.1;break;default:p.armLA=-.95;p.armRA=.95;p.elbowL=-.1;p.elbowR=.1;}p.armLA+=j;p.armRA-=j;p.footLiftL=(s%8==1)?.035:0;p.footLiftR=(s%8==5)?.035:0;return p;}
static JBDPose disco(double t,CGFloat b){JBDPose p=z();double h=t*b/60;CGFloat s=sin(M_PI*h),c=cos(M_PI*h),s2=sin(JBD_TAU*h);BOOL l=((int)floor(h/2)%2==0);p.rootY=.038*(.5-.5*c);p.squash=1-.06*(.5+.5*c);p.lean=.20*s;p.rootX=.095*s;p.headNod=-.1+.22*s2;p.hipDrop=.30*(.5-.5*c);p.kneeOut=.34+.26*fabs(s);if(l){p.armLA=-2.55+.16*s;p.elbowL=-.06;p.armRA=.55+.10*s2;p.elbowR=1.05;}else{p.armRA=2.55+.16*s;p.elbowR=.06;p.armLA=-.55+.10*s2;p.elbowL=-1.05;}double q=fmod(h,32);if(q>28){double k=(q-28)/4;p.spin=k*JBD_TAU;p.hipDrop=.12;p.rootY=.02*sin(k*M_PI);p.armLA=-1.55;p.armRA=1.55;p.elbowL=-.12;p.elbowR=.12;}else p.spin=.05*s;p.footLiftL=.032*fmax(0,s2);p.footLiftR=.032*fmax(0,-s2);return p;}
static JBDPose mania(double t,CGFloat b){JBDPose p=z();double h=t*b/60;CGFloat s=sin(M_PI*h),s2=sin(JBD_TAU*h),s3=sin(JBD_TAU*h*.5),j=.01*jbdNoise(t*3,11);p.rootY=.055*(.5-.5*cos(M_PI*h*2))+.012*fabs(s2);p.squash=1-.09*(.5+.5*cos(M_PI*h*2));p.lean=.26*s3+j;p.spin=.22*s;p.rootX=.085*s3;p.headNod=.30*s2+.08*j*10;p.hipDrop=.34*(.5-.5*s);p.kneeOut=.40+.35*fabs(s2);p.armLA=-1.2+1.75*s2;p.armRA=1.2+1.75*sin(JBD_TAU*h+M_PI*.5);p.elbowL=-.25-.55*fabs(s);p.elbowR=.25+.55*fabs(s);p.footLiftL=.045*fmax(0,s);p.footLiftR=.045*fmax(0,-s);return p;}
JBDPose JBDComputePose(NSInteger style,double t,CGFloat b){if(!(b>=30))b=108;if(!(t==t)||t<0)t=0;switch(style){case JBDStyleRobot:return robot(t,b);case JBDStyleDisco:return disco(t,b);case JBDStyleMania:return mania(t,b);default:return groove(t,b);}}
JBDPose JBDBlendPose(JBDPose a,JBDPose b,CGFloat k){k=jbdClamp(k,0,1);JBDPose o=z();#define L(f) o.f=a.f+(b.f-a.f)*k
L(lean);L(headNod);L(hipDrop);L(kneeOut);L(armLA);L(armRA);L(elbowL);L(elbowR);L(rootX);L(rootY);L(squash);L(spin);L(footLiftL);L(footLiftR);L(footShiftL);L(footShiftR);#undef L return o;}
