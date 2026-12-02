function asym = skewness_sweep(T, o)
% SKEWNESS_SWEEP  Skewness (bias-corrected) of ΔG = G(t + ΔT) - G(t) of every trial for a range of ΔT.
% Settings (o = ΔG settings of the panel):
%   search = [0.05 12000] ΔT swept [s] (cut at the longest trial)
%   log    = true: n values evenly spaced in log ΔT, on the sensor grid, without repeated lags; false: linear with step
%   n = 400, step = 0.3 [s]   (max_search and manual are used by max_skewness_window and the figures)
%   stride = 'grid' (t advances one sensor step) | 'dT' (t advances ΔT: non-overlapping increments)
%   min_n  = 3: fewer increments than this -> NaN (with 'dT' the curve stops at ΔT ~ D / min_n)
% asym.dT (1 x m) [s], asym.s (trials x m): NaN for windows longer than a trial and for trials without sensor log.
    o = with_defaults(o, struct('search', [0.05 12000], 'log', true, 'n', 400, 'step', 0.3, 'max_search', 15, ...
                                'manual', 2.5, 'stride', 'grid', 'min_n', 3), 'skewness_sweep');
    t0 = tic;  fprintf('Skewness of ΔG vs ΔT... ');
    has_G = ~arrayfun(@(e) isempty(e.G), T);
    dt0 = 0.05;  dT_hi = o.search(2);                  % sensor grid [s]; no window longer than the longest trial
    if any(has_G)
        dt0 = min([T(has_G).step]);
        dT_hi = min(dT_hi, max(arrayfun(@(e) numel(e.G) * e.step, T(has_G))));
    end
    if o.log
        dT = unique(max(round(logspace(log10(max(o.search(1), dt0)), log10(dT_hi), o.n) / dt0), 1) * dt0);
    else
        dT = o.search(1):o.step:dT_hi;
    end
    asym = struct('dT', dT, 's', nan(numel(T), numel(dT)));
    for i = find(has_G)
        lags = max(round(dT / T(i).step), 1);
        for j = find(lags < numel(T(i).G))             % windows longer than this trial stay NaN
            x = delta_G(T(i).G, lags(j), o.stride);
            if numel(x) >= max(o.min_n, 3), asym.s(i, j) = skewness(x, 0); end   % 0 = bias-corrected
        end
    end
    fprintf('%.1f s (%d windows, %.2f to %.0f s, stride %s)\n', toc(t0), numel(dT), dT(1), dT(end), o.stride);
end
