# Draws compare/figures from compare/data. Run: python compare/make_graphs.py (needs numpy and matplotlib)
import csv, matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt, numpy as np, os
from matplotlib import font_manager as fm
H=os.path.dirname(os.path.abspath(__file__));D=H+'/data/';O=H+'/figures/';os.makedirs(O,exist_ok=True)
M,A,K='#257de0','#f47230','#16242e'
plt.rcParams.update({'font.size':12,'axes.spines.top':False,'axes.spines.right':False,'axes.grid':True,'grid.color':'#e1e7ea','axes.edgecolor':'#9aa7b0','axes.titlesize':14,'axes.titleweight':'bold','axes.titlelocation':'left','figure.facecolor':'white','lines.linewidth':2.2})
def L(n):
    r=list(csv.reader(open(D+n+'.csv')));h=r[0];d=np.array([[float(x) for x in q] for q in r[1:]]);return {k:d[:,i] for i,k in enumerate(h)}
def draw(n,title,x,events,ylim,parts=('v','a','F','mode'),limit=None):
    d=L(n);f,ax=plt.subplots(len(parts),1,figsize=(10,2.3*len(parts)+.9),sharex=True,height_ratios=[1.7 if p=='v' else 1 for p in parts])
    for p,a in zip(parts,np.atleast_1d(ax)):
        if p=='v':
            vs=d['vset_manual'].copy();vs[vs==0]=np.nan
            a.plot(d['t'],vs,'--',color=K,lw=1.4,label='Set speed');a.plot(d['t'],d['v_manual'],color=M,label='Built by hand');a.plot(d['t'],d['v_ai'],color=A,label='Built by AI')
            a.set_title('Speed [km/h]');a.set_ylim(*ylim);a.legend(ncol=3,frameon=False,loc='lower right',bbox_to_anchor=(1,1.0))
            if limit:
                a.axhline(limit,color='#b3261e',lw=1);a.text(x[1],limit,'limit '+str(limit)+' ',va='bottom',ha='right',color='#b3261e',fontsize=11)
            for t,s in events: a.axvline(t,color='#9aa7b0',lw=1);a.text(t+.15*(x[1]-x[0])/30,ylim[1],s,va='top',fontsize=11,color='#51626e')
        elif p=='a':
            for w,c in(('manual',M),('ai',A)): a.plot(d['t'],np.gradient(d['v_'+w]/3.6,d['t']),color=c)
            a.set_title('Acceleration of the car [m/s²]')
        elif p=='F':
            a.plot(d['t'],d['F_manual'],color=M);a.plot(d['t'],d['F_ai'],color=A);a.set_title('Force cruise asks for [N]')
        else:
            a.step(d['t'],d['mode_manual'],color=M,where='post',lw=4,alpha=.45);a.step(d['t'],d['mode_ai'],color=A,where='post',lw=1.8);a.set_yticks(range(4),['Off','StandBy','Engaged','Override']);a.set_ylim(-.3,3.4);a.set_title('Mode')
    ax=np.atleast_1d(ax);ax[-1].set_xlabel('Time [s]');ax[-1].set_xlim(*x);f.suptitle(title,x=.012,ha='left',fontsize=17,fontweight='bold');f.tight_layout();f.savefig(O+n+'.png',dpi=110);plt.close(f)
draw('full_drive','Full drive: the same behaviour, step by step',(0,40),[(2,'SET'),(5,'+'),(10,'pedal'),(20,'brake'),(25,'RESUME'),(28,'−')],(75,95))
draw('resume_80_to_90','80 to 90: by hand is quicker, by AI is smoother',(13,28),[(15,'RESUME')],(79,92),('v','a','F'),90.5)
draw('hill_5_percent','5% hill at 40 s: no difference',(38,60),[(40,'hill')],(77.5,80.8),('v','F'))
draw('slow_engine','Engine delay 0.8 s: both overshoot too much',(13,28),[(15,'RESUME')],(79,92.6),('v','a'),90.5)
f,a=plt.subplots(figsize=(10,2.5));a.barh(['Built by AI','Built by hand'],[1000,1000],color='#eff4f6');a.barh(['Built by AI','Built by hand'],[544,285],color=[A,M]);a.grid(False)
for y,v in((0,544),(1,285)): a.text(v+12,y,f'{v} of 1,000 pass',va='center',fontweight='bold')
a.set_xticks([]);a.spines['bottom'].set_visible(False);a.spines['left'].set_visible(False);a.set_title('80 to 90 with 1,000 cars that are not perfect (calculated)');f.tight_layout();f.savefig(O+'random_cars.png',dpi=110)
