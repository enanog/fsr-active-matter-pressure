function C = control_compare(T, A, o)
% CONTROL_COMPARE  One row per trial of control_trials with what the pressure figures show, printed to the console:
% duration, G percentiles [uS], % of samples with contact (>= o.contact_counts), skewness and σ of ΔG at the ΔT of
% maximum skewness (A.dT_max) and at the ΔT set by hand (A.dG.manual), same increments as figures 6 and 7 (delta_G).
% Settings: contact_counts = 0.5
% C(i): name, group, dur, n, p50, p90, p99, gmax [uS], contact [%], skew_max, sigma_max, skew_man, sigma_man
    o = with_defaults(o, struct('contact_counts', 0.5), 'control_compare');
    stride = 'grid';  if isfield(A.dG, 'stride'), stride = A.dG.stride; end
    C = struct('name', {T.code}, 'group', {T.group});
    fprintf('\n%-10s %-8s %7s | %8s %8s %8s %9s | %7s | %-24s | %-24s\n', 'segment', 'group', 'dur[s]', 'G p50', 'G p90', 'G p99', 'G max', 'cont[%]', ...
            sprintf('skew / sigma(dG) at dT=%.2f s', A.dT_max), sprintf('skew / sigma(dG) at dT=%.2f s', A.dG.manual));
    for i = 1:numel(T)
        g = T(i).G(isfinite(T(i).G));
        C(i).dur = numel(g) * T(i).step;  C(i).n = numel(g);
        C(i).p50 = pct(g, 0.5);  C(i).p90 = pct(g, 0.9);  C(i).p99 = pct(g, 0.99);  C(i).gmax = max(g);
        C(i).contact = 100 * mean(g >= o.contact_counts * T(i).K);
        [C(i).skew_max, C(i).sigma_max] = inc_stats(T(i), A.dT_max, stride);
        [C(i).skew_man, C(i).sigma_man] = inc_stats(T(i), A.dG.manual, stride);
        fprintf('%-10s %-8s %7.0f | %8.4f %8.4f %8.4f %9.3f | %7.1f | %9.2f / %-12.4g | %9.2f / %-12.4g\n', T(i).code, T(i).group, C(i).dur, ...
                C(i).p50, C(i).p90, C(i).p99, C(i).gmax, C(i).contact, C(i).skew_max, C(i).sigma_max, C(i).skew_man, C(i).sigma_man);
    end
end

function [sk, sd] = inc_stats(t, dT, stride)
    x = delta_G(t.G, dT / t.step, stride);
    sk = NaN;  sd = NaN;
    if numel(x) >= 3, sk = skewness(x, 0);  sd = std(x); end
end
