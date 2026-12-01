function C = classify_states(E, threshold, k_sigma, smooth_s, min_dur_s)
% CLASSIFY_STATES  Jam (1) / free (2) / not used (0) for every frame and sensor sample, with two thresholds of Vs
% (V smoothed over SMOOTH_S [s]), each the same for every trial: C(1) = THRESHOLD, C(2) = estimated from all the
% trials (10^(mode - K_SIGMA x sigma) of log10 Vs). Stretches shorter than MIN_DUR_S [s] -> 0. A sensor sample takes the
% state of its nearest frame (0 if farther than one frame). E needs V, t, ts, desfase (as load_trials).
% C(c).umbral [mm/s], C(c).nombre, C(c).est{i} (frames), C(c).est_s{i} and C(c).tramo_s{i} (sensor samples; tramo =
% id of the stretch, so increments never join two different stretches). Kept with these names for figuras.m.
    n = numel(E);
    Vs = arrayfun(@(e) movmean(e.V, smooth_s, 'omitnan', 'SamplePoints', e.t), E, 'UniformOutput', false);
    u = [threshold, estimated_threshold(vertcat(Vs{:}), k_sigma)];
    C = struct('umbral', num2cell(u), 'nombre', {sprintf('manual %.2f mm/s', u(1)), sprintf('estimado %.2f mm/s', u(2))}, ...
               'est', {cell(1, n)}, 'est_s', {cell(1, n)}, 'tramo_s', {cell(1, n)});
    for i = 1:n
        j = zeros(size(E(i).ts));                      % frame of every sensor sample
        if ~isempty(E(i).ts)
            tv = E(i).ts - E(i).desfase;
            k = interp1(E(i).t, (1:numel(E(i).t))', tv, 'nearest');
            ok = ~isnan(k);
            ok(ok) = abs(tv(ok) - E(i).t(k(ok))) <= median(diff(E(i).t));
            j(ok) = k(ok);
        end
        for c = 1:2
            est = 1 * (Vs{i} < u(c)) + 2 * (Vs{i} > u(c));
            stretch = cumsum([1; diff(est(:)) ~= 0]);
            dur = accumarray(stretch, 1) * median(diff(E(i).t));   % length of every stretch [s]
            est(dur(stretch) < min_dur_s) = 0;
            stretch = cumsum([1; diff(est(:)) ~= 0]);
            C(c).est{i} = est;
            C(c).est_s{i} = zeros(size(j));  C(c).tramo_s{i} = zeros(size(j));
            C(c).est_s{i}(j > 0) = est(j(j > 0));  C(c).tramo_s{i}(j > 0) = stretch(j(j > 0));
        end
    end
end

function u = estimated_threshold(Vs, k_sigma)
    % 10^(mode - K_SIGMA * sigma) of log10(Vs). The mode is the typical free speed; the half above it has no jams, so
    % its rms distance to the mode is the width of the free fluctuations (sigma). Jams only add a low tail.
    x = log10(Vs(Vs > 0 & isfinite(Vs)));
    [f, xi] = ksdensity(x, 'NumPoints', 400);
    [~, j] = max(f);
    u = 10 ^ (xi(j) - k_sigma * sqrt(mean((x(x > xi(j)) - xi(j)) .^ 2)));
end
