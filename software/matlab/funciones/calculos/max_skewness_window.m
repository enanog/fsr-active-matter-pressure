function [dT_max, s_max] = max_skewness_window(asym, o)
% MAX_SKEWNESS_WINDOW  Window of maximum skewness of the set: the ΔT ≤ o.max_search (and inside o.search) where the
% mean over the trials of |skewness of ΔG| is largest. Long windows are left out: each ΔG pairs [0, D - ΔT] with
% [ΔT, D] of the trial, so one or two big events near the start or the end decide the skewness there.
% s_max = that mean |skewness|. Settings: the ΔG settings of the panel (search, max_search, manual).
    o = with_defaults(o, struct('search', [0.05 12000], 'log', true, 'n', 400, 'step', 0.3, 'max_search', 15, ...
                                'manual', 2.5, 'stride', 'grid', 'min_n', 3), 'max_skewness_window');
    has = any(isfinite(asym.s), 2);
    m = mean(abs(asym.s(has, :)), 1, 'omitnan');
    m(asym.dT < o.search(1) | asym.dT > min(o.search(2), o.max_search)) = NaN;
    if any(has) && all(isnan(m))
        error('No window to search the maximum skewness in: max_search = %g s is below the swept ΔT.', o.max_search);
    end
    [s_max, j] = max(m);  dT_max = asym.dT(j);
    fprintf('ΔT of maximum skewness of the set = %.2f s (mean |skewness| = %.2f, searched for ΔT ≤ %g s); manual ΔT = %.2f s\n', ...
            dT_max, s_max, min(o.search(2), o.max_search), o.manual);
end
