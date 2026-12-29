import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from cc_sim import *
import analyze as A
S1,S2,S3,S4='#2a78d6','#eb6834','#1baf7a','#6250d6'; INK='#0b0b0b'; INK2='#52514e'; GRID='#e4e3df'; SURF='#fcfcfb'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':9,'axes.edgecolor':GRID,'axes.labelcolor':INK2,'xtick.color':INK2,'ytick.color':INK2,
  'axes.grid':True,'grid.color':GRID,'grid.linewidth':0.6,'figure.facecolor':SURF,'axes.facecolor':SURF,'axes.spines.top':False,'axes.spines.right':False,'lines.linewidth':2})
MN={0:'OFF',1:'STANDBY',2:'ENGAGED',3:'OVERRIDE'}
def panel(key, title, fname, extra=None):
    L=simulate(*TC[key]); t=L['t']
    fig,ax=plt.subplots(4,1,figsize=(8,8.2),sharex=True,gridspec_kw={'height_ratios':[3,2,2,1.3]})
    vs=np.where(L['vset']>0,L['vset'],np.nan); ax[0].plot(t,vs,color=S2,lw=1.6,drawstyle='steps-post',label='Set speed')
    ax[0].plot(t,L['v'],color=S1,label='Vehicle speed'); ax[0].set_ylabel('Speed (km/h)')
    ax[0].legend(loc='lower right',frameon=False); ax[0].set_title(title,loc='left',color=INK,fontsize=11,fontweight='bold')
    ax[1].plot(t,L['Fact'],color=S1,label='Actuator force'); ax[1].plot(t,L['Fcc'],color=S2,lw=1.2,label='CC command')
    if L['Fdrv'].max()>0: ax[1].plot(t,L['Fdrv'],color=S3,lw=1.2,label='Driver pedal force')
    ax[1].set_ylabel('Force (N)'); ax[1].legend(loc='center right',frameon=False,fontsize=8)
    ax[2].plot(t,L['a_cmd'],color=S1,label='CC accel command'); ax[2].axhline(2,color=INK2,lw=1,ls='--'); ax[2].axhline(-2,color=INK2,lw=1,ls='--')
    ax[2].text(t[-1],2,' ±2 m/s² limit',va='bottom',ha='right',color=INK2,fontsize=8); ax[2].set_ylim(-2.5,2.5); ax[2].set_ylabel('Accel (m/s²)')
    ax[3].plot(t,L['mode'],color=S4,drawstyle='steps-post'); ax[3].set_yticks([0,1,2,3]); ax[3].set_yticklabels([MN[i] for i in range(4)],fontsize=7.5)
    ax[3].set_ylabel('Mode'); ax[3].set_xlabel('Time (s)')
    if extra: extra(ax,L)
    fig.tight_layout(); fig.savefig('out/'+fname,dpi=150); plt.close(fig)
def g(ax,L):
    a2=ax[2]; t=L['t']; a2.fill_between(t,-2.5,-2.5+L['grade']/5*0.6,color=GRID,step='post'); a2.text(25,-2.3,'grade 0 → 5 %',color=INK2,fontsize=8)
panel('TC-06','TC-06  Set-speed step 80 → 90 km/h (REQ-06, REQ-07)','tc06_step.png')
panel('TC-07','TC-07  Uphill grade 0 → 5 % at t = 20 s (REQ-08)','tc07_grade.png',g)
panel('TC-04/05','TC-04/05  Brake (1 s) at 20 s, RESUME at 30 s (REQ-04, REQ-05)','tc04_05_brake_resume.png')
panel('TC-08','TC-08  Driver accelerator override 15–20 s (REQ-09)','tc08_override.png')
panel('TC-03','TC-03  3× short ACCEL, 1× long DECEL (REQ-03)','tc03_buttons.png')
panel('TC-01','TC-01  Driver accelerates 40 → 60 km/h, SET at 15 s (REQ-01, REQ-02)','tc01_engage.png')
# Bode
fig,ax=plt.subplots(2,1,figsize=(8,5.5),sharex=True)
for vk,c,ls in [(50,S1,'-'),(80,S2,'--'),(120,S3,':')]:
    pm,gm,wc,w,mag,ph=A.margins(vk); m=(w>1e-2)&(w<1e2)
    ax[0].semilogx(w[m],20*np.log10(mag[m]),color=c,ls=ls,label=f'{vk} km/h  (PM {pm:.0f}°, GM {gm:.0f} dB)'); ax[1].semilogx(w[m],ph[m],color=c,ls=ls)
ax[0].axhline(0,color=INK2,lw=1); ax[1].axhline(-180,color=INK2,lw=1); ax[1].axhline(-130,color=INK2,lw=1,ls='--'); ax[1].text(0.012,-127,'PM = 50° line',color=INK2,fontsize=8)
ax[0].set_ylabel('Magnitude (dB)'); ax[1].set_ylabel('Phase (deg)'); ax[1].set_xlabel('Frequency (rad/s)')
ax[0].legend(frameon=False,fontsize=8); ax[0].set_title('Open-loop Bode at 50 / 80 / 120 km/h (REQ-11) — curves coincide: drag feed-forward makes the loop speed-independent',loc='left',color=INK,fontsize=9.5,fontweight='bold')
fig.tight_layout(); fig.savefig('out/bode_margins.png',dpi=150); plt.close(fig)
