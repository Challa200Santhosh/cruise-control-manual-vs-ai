import numpy as np, json
from cc_sim import *
res = {}
def rec(tc, req, ok, meas, lim): res[tc+' '+req] = dict(pass_=bool(ok), measured=meas, limit=lim)
Ts=P['Ts']
# TC-01
L=simulate(*TC['TC-01']); t=L['t']; i=t>=25
rec('TC-01','REQ-01/02', L['vset'][-1]==60 and np.abs(L['v'][i]-60).max()<=0.5 and L['mode'][-1]==ENGAGED,
    f"v_set={L['vset'][-1]:.0f} km/h, max|v-60| after 25 s={np.abs(L['v'][i]-60).max():.2f} km/h", "v_set=60, ±0.5 km/h")
res_logs={'TC-01':L}
# TC-02
for k,vv in [('TC-02a',25),('TC-02b',135)]:
    L=simulate(*TC[k]); rec(k,'REQ-01', (L['mode']!=ENGAGED).all(), f"SET at {vv} km/h → max mode={int(L['mode'].max())} (1=STANDBY)", "never ENGAGED")
# TC-03
L=simulate(*TC['TC-03']); t=L['t']
v20=L['vset'][int(20/Ts)]; vend=L['vset'][-1]
rec('TC-03','REQ-03', v20==83 and vend==78, f"after 3 short ACCEL: {v20:.0f}; after long DECEL: {vend:.0f}", "83 then 78"); res_logs['TC-03']=L
L=simulate(*TC['TC-03b']); rec('TC-03b','REQ-03', L['vset'].max()==130, f"3 ACCEL from 128: v_set max={L['vset'].max():.0f}", "clamped at 130")
# TC-04/05
L=simulate(*TC['TC-04/05']); t=L['t']; kb=np.argmax(t>=20); ks=np.argmax((L['mode']==STANDBY)&(t>=20))
lat=(ks-kb)*Ts*1000
rec('TC-04','REQ-04', lat<=50 and (L['Fcc'][ks:ks+100]==0).all(), f"disengage latency={lat:.0f} ms, F_cc=0", "≤50 ms, F_cc=0")
i=t>=50
rec('TC-05','REQ-05', L['mode'][-1]==ENGAGED and abs(L['v'][-1]-80)<=0.5, f"after RESUME mode={int(L['mode'][-1])}, v={L['v'][-1]:.2f} km/h", "ENGAGED, back to 80"); res_logs['TC-04/05']=L
# TC-06
L=simulate(*TC['TC-06']); t=L['t']; v=L['v']
k90=np.argmax(L['vset']>=90); t90=t[k90]
os_=(v[k90:].max()-90)/10*100
out=np.where(np.abs(v[k90:]-90)>0.5)[0]; ts=t[k90+out[-1]]-t[k90] if len(out) else 0
k85=np.argmax(L['vset']>=85); tstep=t[k85]
ts_from_first=t[k90+out[-1]]-tstep if len(out) else 0
sse=abs(v[-1]-90); amax=np.abs(L['a_cmd']).max()
rec('TC-06','REQ-06', os_<=5 and ts_from_first<=10 and sse<=0.5,
    f"overshoot={os_:.1f} %, settling={ts_from_first:.1f} s (from first set-speed change), ss error={sse:.2f} km/h",
    "≤5 %, ≤10 s, ≤0.5 km/h")
rec('TC-06','REQ-07', amax<=2.0, f"max |a_cmd|={amax:.2f} m/s²", "≤2.0 m/s²"); res_logs['TC-06']=L
# TC-07
L=simulate(*TC['TC-07']); t=L['t']; v=L['v']; i=t>=20
dev=80-v[i].min(); out=np.where(np.abs(v-80)>0.5)[0]; tr=t[out[-1]]-20 if len(out) else 0
amax=np.abs(L['a_cmd']).max()
rec('TC-07','REQ-08', dev<=3 and tr<=15, f"max deviation={dev:.2f} km/h, recovery to ±0.5 in {tr:.1f} s", "≤3 km/h, ≤15 s")
rec('TC-07','REQ-07', amax<=2.0, f"max |a_cmd|={amax:.2f} m/s²", "≤2.0 m/s²"); res_logs['TC-07']=L
# TC-08
L=simulate(*TC['TC-08']); t=L['t']
ovr=(L['mode'][(t>15.2)&(t<20)]==OVERRIDE).all(); kept=(L['vset'][t>15]==80).all(); back=L['mode'][-1]==ENGAGED and abs(L['v'][-1]-80)<=0.5
rec('TC-08','REQ-09', ovr and kept and back, f"OVERRIDE during pedal={ovr}, v_set kept={kept}, resumed & v_end={L['v'][-1]:.2f}", "OVERRIDE, v_set kept, resume"); res_logs['TC-08']=L

# REQ-11 margins
def margins(vk):
    v0=vk/3.6; k=P['rho']*P['Cd']*P['A']*v0
    w=np.logspace(-3,3,200000); s=1j*w
    Lw=(C['Kp']*s+C['Ki'])/s/(s*(P['tau']*s+1+k*P['tau']/P['m']))*np.exp(-s*(P['Ts']/2+P['Ts']))  # ZOH + 1-step compute delay
    mag=np.abs(Lw); ph=np.unwrap(np.angle(Lw))*180/np.pi
    ic=np.argmin(np.abs(mag-1)); pm=180+ph[ic]
    ip=np.where(np.diff(np.sign(ph+180)))[0]; gm=-20*np.log10(mag[ip[0]]) if len(ip) else np.inf
    return pm,gm,w[ic],w,mag,ph
for vk in [50,80,120]:
    pm,gm,wc,*_=margins(vk)
    rec(f'Lin@{vk}','REQ-11', pm>=50 and gm>=6, f"PM={pm:.1f}°, GM={gm:.1f} dB, ωc={wc:.2f} rad/s", "PM≥50°, GM≥6 dB")
for k,v in res.items(): print(('PASS' if v['pass_'] else 'FAIL'), k, '|', v['measured'])

if __name__ == '__main__':
    lines=['# Cruise Control — MIL test report (Python reference simulation)','',
           'Same equations, parameters and logic as the Simulink models (SPEC.md §3, controller Ts = 10 ms, plant 1 ms).','',
           '| Test | Requirement | Result | Measured | Limit |','|---|---|---|---|---|']
    for k,v in res.items():
        tc,req=k.split(' ',1); lines.append(f"| {tc} | {req} | {'PASS' if v['pass_'] else 'FAIL'} | {v['measured'].replace('|','')} | {v['limit']} |")
    n=sum(v['pass_'] for v in res.values()); lines+=['',f'**{n}/{len(res)} checks passed.**','',
     f"Controller: Kp = {C['Kp']}, Ki = {C['Ki']} 1/s, back-calculation Kb = {C['Kb']}, set-speed ramp {C['ramp']} m/s², accel limit ±{C['a_max']} m/s², 2-DOF reference model (τ = {P['tau']} s), road-load + accel feed-forward."]
    open('out/test_report.md','w').write('\n'.join(lines)+'\n')
