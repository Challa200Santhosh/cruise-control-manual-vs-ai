// 1,000 different cars, the same two controllers. Run: node compare/random_cars.js
// The controllers still believe the car weighs 1500 kg and the engine needs 0.3 s.
// The ranges are assumptions for teaching. Replace them with measured data.
const { CC } = require('../docs/sim.js');
let seed = 1; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
const between = (a, b) => a + (b - a) * rnd();
const n = 1000, ok = { manual: { resume: 0, hill: 0 }, ai: { resume: 0, hill: 0 } }, worst = { manual: 0, ai: 0 }, only = { manual: 0, ai: 0 };
const cars = [];
for (let i = 0; i < n; i++) {
  const car = { m: between(1200, 2200), tau: between(0.1, 0.8), k: CC.N.k * between(0.8, 1.2), Crr: CC.N.Crr * between(0.8, 1.2) };
  const row = { m: car.m, tau: car.tau };
  for (const who of ['manual', 'ai'])
    for (const d of ['resume', 'hill']) {
      const j = CC.judge(d, CC.run(who, CC.DRIVES[d], car));
      if (j.pass) ok[who][d]++;
      if (d === 'resume') { worst[who] = Math.max(worst[who], j.over); row[who] = j.over; row[who + 'ok'] = j.pass; }
    }
  if (row.manualok && !row.aiok) only.manual++; if (row.aiok && !row.manualok) only.ai++;
  cars.push(row);
}
console.log('cars that pass, of', n); console.table(ok);
console.log('worst overshoot [km/h]', worst, 'passes only in one:', only);
for (const lim of [0.2, 0.3, 0.4, 0.5, 0.6]) { const c = cars.filter(x => x.tau < lim); console.log('engine delay below', lim, 's:', c.length, 'cars, manual', c.filter(x => x.manualok).length, 'ai', c.filter(x => x.aiok).length); }
module.exports = { ok, worst, cars };
