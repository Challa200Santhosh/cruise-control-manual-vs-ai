function [SCN, T, v0_kph, desc] = cc_scenario(name)
%CC_SCENARIO  Test-case input definitions (SPEC §4).
%   SCN = [t cc_on set res acc dec brake pedal_cmd grade drv_en drv_tgt_kph], 10 ms grid.
%   Events are windows {signal, t_start, t_end, value}. Before the first SET press,
%   a driver model holds the initial speed (unless the TC defines its own driver window).
press = @(t) [t t+0.1];
switch name
    case 'TC-01', T=45; v0_kph=40; desc='Driver accelerates 40 -> 60 km/h, SET at 15 s';
        ev = {'drv',[0 14],60; 'set',press(15),1};
    case 'TC-02a', T=10; v0_kph=25;  desc='SET at 25 km/h (below range)';
        ev = {'set',press(2),1};
    case 'TC-02b', T=10; v0_kph=135; desc='SET at 135 km/h (above range)';
        ev = {'set',press(2),1};
    case 'TC-03', T=50; v0_kph=80; desc='3 short ACCEL, 1 long DECEL';
        ev = {'set',press(2),1; 'acc',press(10),1; 'acc',press(12),1; 'acc',press(14),1; 'dec',[25 26.2],1};
    case 'TC-03b', T=20; v0_kph=128; desc='3 short ACCEL from 128 km/h (upper limit)';
        ev = {'set',press(2),1; 'acc',press(10),1; 'acc',press(12),1; 'acc',press(14),1};
    case 'TC-04/05', T=60; v0_kph=80; desc='Brake 1 s at 20 s, RESUME at 30 s';
        ev = {'set',press(2),1; 'brake',[20 21],1; 'res',press(30),1};
    case 'TC-06', T=50; v0_kph=80; desc='Set speed 80 -> 90 (ACCEL held 1.7 s)';
        ev = {'set',press(2),1; 'acc',[10 11.7],1};
    case 'TC-07', T=60; v0_kph=80; desc='Grade 0 -> 5 % at 20 s';
        ev = {'set',press(2),1; 'grade',[20 1e9],5};
    case 'TC-08', T=50; v0_kph=80; desc='Accel pedal 30 % from 15 to 20 s';
        ev = {'set',press(2),1; 'pedal',[15 20],0.30};
    otherwise, error('Unknown scenario %s', name);
end
% event list: {sig, [t_start t_end], val}
E = ev;
if ~any(strcmp(E(:,1),'drv'))
    iset = find(strcmp(E(:,1),'set'),1);
    E(end+1,:) = {'drv',[0 E{iset,2}(1)],v0_kph};
end
cols = {'cc_on','set','res','acc','dec','brake','pedal','grade','drv','drv_tgt'};
t = (0:0.01:T)';
U = zeros(numel(t), numel(cols));
U(t >= 0.5, 1) = 1;                                   % CC main switch ON at 0.5 s
for k = 1:size(E,1)
    w = t >= E{k,2}(1) - 1e-9 & t < E{k,2}(2) - 1e-9;
    if strcmp(E{k,1},'drv')
        U(w,9) = 1; U(w,10) = E{k,3};
    else
        U(w, strcmp(cols,E{k,1})) = E{k,3};
    end
end
SCN = [t U];
end
