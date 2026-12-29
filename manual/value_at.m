function y = value_at(sig, t)
% Value of a logged signal at time t: the last sample at or before t.
y = double(sig.Data(find(sig.Time <= t + 1e-6, 1, 'last')));
end
