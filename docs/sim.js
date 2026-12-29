// Both cruise controls, written out step by step. The same equations as the
// Simulink models: 1 ms for the car, 10 ms for the controller.
// Used by the website and by compare/random_cars.js.
(function (root) {
  const N = { m: 1500, k: 0.5 * 1.225 * 0.30 * 2.2, Crr: 0.012, g: 9.81, tau: 0.30, Fmax: 4500, Fmin: -1500 };
  const clip = (x, a, b) => Math.min(Math.max(x, a), b);

  // d: v0, plus, minus, pedal, brake, resume (times in s, 99 = never), hill (%), T
  // car: what the real car is. The controller still believes the numbers in N.
  // f: fault, one of '', 'brake', 'Ki', 'Kb', 'limit'
  function run(who, d, car, f) {
    car = Object.assign({}, N, car || {}); f = f || '';
    const T = d.T || 60, ai = who === 'ai', Kp = 1, Ki = f === 'Ki' ? 0 : 0.15, Kb = f === 'Kb' ? 0 : 2;
    const lim = f === 'limit' ? 99 : 2, roll = N.Crr * N.m * N.g, realRoll = car.Crr * car.m * car.g;
    let v = d.v0 / 3.6, F0 = car.k * v * v + realRoll, F = F0;
    let mode = 0, vset = 0, I = 0, Fc = 0, a = 0, vref = v, vrm = v, maxA = 0;
    const out = { t: [], v: [], vset: [], mode: [], F: [], a: [], Fact: [] };
    const at = (k, s) => k === Math.round(s * 100);
    for (let i = 0; i <= T * 1000; i++) {
      const t = i / 1000;
      const pedal = (t < 2 ? F0 / N.Fmax : 0) + (t >= d.pedal && t < d.pedal + 5 ? 0.3 : 0);
      if (i % 10 === 0) {
        const k = i / 10, on = k >= 100, old = mode, q = v * 3.6;
        const set = at(k, 2), res = at(k, d.resume);
        // the hand-built logic counts a press when it starts, the AI logic when it ends
        const wait = ai ? 0.2 : 0, step = (at(k, d.plus + wait) ? 1 : 0) - (at(k, d.minus + wait) ? 1 : 0);
        const brake = t >= d.brake && t < d.brake + 0.5, ok = q >= 30 && q <= 130 && !brake;
        const leave = (brake && f !== 'brake') || q < 25 || q > 135;
        if (mode === 0) { if (on) mode = 1; }
        else if (mode === 1) { if (set && ok) { vset = Math.round(q); mode = 2; } else if (res && vset > 0 && ok) mode = 2; }
        else if (mode === 2) { if (leave) mode = 1; else if (pedal > 0.10) mode = 3; else vset = clip(vset + step, 30, 130); }
        else { if (leave) mode = 1; else if (pedal < 0.05) mode = 2; else if (ai) vset = clip(vset + step, 30, 130); }

        if (mode === 2) {
          const goal = vset / 3.6;
          let e, ff = 0;
          if (ai) {                                      // AI: walk the target up slowly, then track it
            const dv = clip(goal - vref, -0.01, 0.01);   // 1 m/s^2
            vref += dv; ff = dv / 0.01; vrm += 0.01 / N.tau * (vref - vrm); e = vrm - v;
          } else {                                       // manual: react to the full error at once
            if (old !== 2) I = 0;
            e = goal - v;
          }
          const u = ff + Kp * e + I;
          a = clip(u, -lim, lim); I += 0.01 * (Ki * e + Kb * (a - u));
          Fc = N.m * a + N.k * v * v + roll;
          if (ai) Fc = clip(Fc, N.Fmin, N.Fmax);
          maxA = Math.max(maxA, Math.abs(a));
        } else { Fc = 0; a = 0; I = 0; vref = vrm = v; }
        if (i % 50 === 0) {
          out.t.push(t); out.v.push(v * 3.6); out.vset.push(vset); out.mode.push(mode);
          out.F.push(Fc); out.a.push(a); out.Fact.push(F);
        }
      }
      const th = Math.atan((t >= 40 ? d.hill : 0) / 100), cmd = clip(Fc + N.Fmax * pedal, car.Fmin, car.Fmax);
      F += 0.001 * (cmd - F) / car.tau;
      v += 0.001 * (F - car.k * v * v - realRoll * Math.cos(th) - car.m * car.g * Math.sin(th)) / car.m;
      if (v < 0) v = 0;
    }
    out.maxA = maxA;
    return out;
  }

  const DRIVES = {
    full:   { v0: 80, plus: 5,  pedal: 10, brake: 20, resume: 25, minus: 28, hill: 0 },
    resume: { v0: 90, plus: 99, pedal: 99, brake: 5,  resume: 15, minus: 99, hill: 0 },
    hill:   { v0: 80, plus: 99, pedal: 99, brake: 99, resume: 99, minus: 99, hill: 5 }
  };

  // Measures with the limits of REQ-06 and REQ-08
  function judge(name, r) {
    const from = name === 'resume' ? 15 : 40, goal = name === 'resume' ? 90 : 80;
    let hi = -1e9, lo = 1e9, last = 0;
    r.t.forEach((t, i) => { if (t >= from) { hi = Math.max(hi, r.v[i]); lo = Math.min(lo, r.v[i]); if (Math.abs(r.v[i] - goal) > 0.5) last = t - from; } });
    return name === 'resume'
      ? { over: hi - 90, time: last, pass: hi - 90 <= 0.5 && last <= 10 }
      : { dip: 80 - lo, time: last, pass: 80 - lo <= 3 && last <= 15 };
  }
  root.CC = { run, judge, DRIVES, N };
})(typeof module !== 'undefined' ? module.exports : window);
