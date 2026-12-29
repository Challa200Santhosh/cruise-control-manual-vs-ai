import numpy as np
# ---------- parameters (SPEC §3) ----------
P = dict(m=1500., Cd=0.30, A=2.2, rho=1.225, Crr=0.012, g=9.81, tau=0.30,
         Fmax=4500., Fmin=-1500., Ts=0.01, Fbrake_max=9000.)
C = dict(Kp=1.0, Ki=0.15, Kb=2.0, a_max=2.0, a_min=-2.0, ramp=1.0,
         vmin=30., vmax=130., hyst=5., long_t=0.8, ovr_on=0.10, ovr_off=0.05, drv_K=0.30)
OFF, STANDBY, ENGAGED, OVERRIDE = 0, 1, 2, 3
kph = 3.6

def drag(v): return 0.5*P['rho']*P['Cd']*P['A']*v*v
def simulate(sc, T, v0_kph):
    Ts = P['Ts']; n = int(round(T/Ts)); dt_p = 0.001; sub = int(Ts/dt_p)
    v = v0_kph/kph; Fact = drag(v)+P['Crr']*P['m']*P['g']  # trimmed
    mode = OFF; vset = 0.; vset_last = 0.; vref = v; vrm = v; I = 0.
    prev = dict(set=0, res=0, acc=0, dec=0); hold = dict(acc=0., dec=0.); long_done = dict(acc=0, dec=0)
    log = {k: np.zeros(n) for k in ['t','v','vset','vref','mode','Fcc','Fdrv','Fact','a_cmd','pedal','grade','a_veh','brake']}
    for k in range(n):
        t = k*Ts; u = sc(t, v*kph)
        # ---- SetSpeed button edge detection ----
        rise = {b: u[b] and not prev[b] for b in ['set','res']}
        delta = 0.
        for b, s in [('acc', +1), ('dec', -1)]:
            if u[b]:
                hold[b] += Ts
                if hold[b] >= C['long_t']*(long_done[b]+1) - 1e-9: delta += 5*s; long_done[b] += 1
            else:
                if prev[b] and not long_done[b]: delta += 1*s
                hold[b] = 0.; long_done[b] = 0
        prev.update({b: u[b] for b in ['set','res','acc','dec']})
        vk = v*kph; in_range = C['vmin'] <= vk <= C['vmax']
        in_hold = C['vmin']-C['hyst'] <= vk <= C['vmax']+C['hyst']
        # ---- mode logic (Stateflow equivalent) ----
        if not u['cc_on']: mode = OFF
        elif mode == OFF: mode = STANDBY
        elif mode == STANDBY:
            if (rise['set'] or (rise['res'] and vset_last > 0)) and in_range and not u['brake']:
                if rise['set']: vset = float(np.round(vk))
                else: vset = vset_last
                mode = ENGAGED; vref = v; vrm = v; I = 0.
        elif mode in (ENGAGED, OVERRIDE):
            if u['brake'] or not in_hold: mode = STANDBY; vset_last = vset
            elif mode == ENGAGED and u['pedal'] > C['ovr_on']: mode = OVERRIDE
            elif mode == OVERRIDE and u['pedal'] < C['ovr_off']: mode = ENGAGED; vref = v; vrm = v; I = 0.
            elif mode == ENGAGED and rise['set']: vset = float(np.round(vk))
        if mode in (ENGAGED, OVERRIDE) and delta: vset = float(np.clip(vset+delta, C['vmin'], C['vmax']))
        if mode in (ENGAGED, OVERRIDE): vset_last = vset
        # ---- speed controller ----
        if mode == ENGAGED:
            tgt = vset/kph
            dv = np.clip(tgt - vref, -C['ramp']*Ts, C['ramp']*Ts)
            vref += dv; a_ff = dv/Ts
            vrm += Ts/P['tau']*(vref - vrm)      # reference model = actuator lag (2-DOF)
            e = vrm - v
            a_uns = a_ff + C['Kp']*e + I
            a_cmd = np.clip(a_uns, C['a_min'], C['a_max'])
            I += C['Ki']*Ts*e + C['Kb']*Ts*(a_cmd - a_uns)
            Fcc = np.clip(P['m']*a_cmd + drag(v) + P['Crr']*P['m']*P['g'], P['Fmin'], P['Fmax'])
        else:
            vref = v; vrm = v; I = 0.; a_cmd = 0.; Fcc = 0.
        Fdrv = u['pedal']*P['Fmax']
        Fcmd = np.clip(Fcc + Fdrv, P['Fmin'], P['Fmax'])
        th = np.arctan(u['grade']/100)
        Fb = u['brake']*P['Fbrake_max']*(v > 0.05)
        for _ in range(sub):   # plant at 1 ms
            Fact += dt_p*(Fcmd - Fact)/P['tau']
            acc = (Fact - drag(v) - P['Crr']*P['m']*P['g']*np.cos(th) - P['m']*P['g']*np.sin(th) - Fb)/P['m']
            v = max(v + dt_p*acc, 0.)
        for key, val in [('t',t),('v',v*kph),('vset',vset),('vref',vref*kph),('mode',mode),('Fcc',Fcc),('Fdrv',Fdrv),
                         ('Fact',Fact),('a_cmd',a_cmd),('pedal',u['pedal']),('grade',u['grade']),('a_veh',acc),('brake',u['brake'])]:
            log[key][k] = val
    return log

def scen(**ev):
    if 'drv' not in ev and 'set' in ev and 'v0' in ev:
        ev['drv'] = [(0, ev['set'][0][0], ev['v0'])]
    ev.pop('v0', None)
    """ev: dict signal -> list of (t_start, t_end, value) ; drv=(t0,t1,target_kph)"""
    def f(t, vk):
        u = dict(cc_on=0, set=0, res=0, acc=0, dec=0, brake=0, pedal=0., grade=0.)
        for sig, lst in ev.items():
            if sig == 'drv': continue
            for a, b, val in lst:
                if a <= t < b: u[sig] = val
        if 'drv' in ev:
            for a, b, tgt in ev['drv']:
                if a <= t < b:
                    v_ = vk/kph; trim = (drag(v_) + P['Crr']*P['m']*P['g'])/P['Fmax']
                    u['pedal'] = max(u['pedal'], float(np.clip(trim + C['drv_K']*(tgt - vk)/kph, 0, 1)))
        return u
    return f
on = [(0.5, 1e9, 1)]
def press(t, d=0.1): return (t, t+d, 1)
TC = {
 'TC-01': (scen(cc_on=on, drv=[(0, 14, 60)], set=[press(15)]), 45, 40),
 'TC-02a': (scen(cc_on=on, set=[press(2)], v0=25), 10, 25),
 'TC-02b': (scen(cc_on=on, set=[press(2)], v0=135), 10, 135),
 'TC-03': (scen(cc_on=on, set=[press(2)], acc=[press(10),press(12),press(14)], dec=[(25, 26.2, 1)], v0=80), 50, 80),
 'TC-03b': (scen(cc_on=on, set=[press(2)], acc=[press(10),press(12),press(14)], v0=128), 20, 128),
 'TC-04/05': (scen(cc_on=on, set=[press(2)], brake=[(20, 21, 1)], res=[press(30)], v0=80), 60, 80),
 'TC-06': (scen(cc_on=on, set=[press(2)], acc=[(10, 11.7, 1)], v0=80), 50, 80),
 'TC-07': (scen(cc_on=on, set=[press(2)], grade=[(20, 1e9, 5.)], v0=80), 60, 80),
 'TC-08': (scen(cc_on=on, set=[press(2)], pedal=[(15, 20, 0.30)], v0=80), 50, 80),
}
