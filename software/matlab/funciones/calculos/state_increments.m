function d = state_increments(x, L, est, stretch, state)
% STATE_INCREMENTS  x(j + L) - x(j) for the pairs whose two ends are in the same stretch of state STATE (finite
% values only). est, stretch = state and stretch id of every sample (classify_states).
    a = (1:numel(x) - L)';  b = a + L;
    ok = est(a) == state & stretch(a) == stretch(b);
    d = x(b(ok)) - x(a(ok));
    d = d(isfinite(d));
end
