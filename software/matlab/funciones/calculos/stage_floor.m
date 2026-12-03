function R = stage_floor(L, S, o)
% STAGE_FLOOR  No-contact floor of every stretch of CONTROL_STAGES, in ADC counts (as read, no baseline).
% Settings: cap_counts = 5 (mode only looks under it), contact_counts = 0.5 (a sample >= this is contact), bin = 0.01,
%           block_s = 10 and min_block_samples = 20 (window-to-window noise, see block_medians)
% R(k): k, kind, group, omit, dur [s], n samples,
%   mode      most frequent value under the cap, bins of o.bin (criterion of G_floor_windows; quantised at o.bin)
%   med, p10, p90, sd   median, 10 / 90 percentile and standard deviation of the no-contact samples (< contact_counts)
%   sd_block, n_block   standard deviation of the 10 s block medians [counts] and number of blocks (noise of the level)
%   se        standard error of the level = sd_block / sqrt(n_block)
%   contact   fraction of samples >= contact_counts;   clip0  mean fraction of conversions clipped at 0
%   mean_all  mean of every sample (includes contacts)
    o = with_defaults(o, struct('cap_counts', 5, 'contact_counts', 0.5, 'bin', 0.01, 'block_s', 10, ...
                                'min_block_samples', 20), 'stage_floor');
    R = struct('k', num2cell(1:numel(S)));
    for k = 1:numel(S)
        m = L.t >= S(k).t0 & L.t < S(k).t1;
        c = L.adc(m);  nc = c(c < o.contact_counts);
        R(k).kind = S(k).kind;  R(k).group = S(k).group;  R(k).omit = S(k).omit;
        R(k).dur = S(k).t1 - S(k).t0;  R(k).n = numel(c);
        R(k).mode = floor_mode(c, o.bin, o.cap_counts);
        R(k).med = median(nc);  R(k).p10 = pct(nc, 0.10);  R(k).p90 = pct(nc, 0.90);  R(k).sd = std(nc);
        [R(k).sd_block, R(k).n_block] = block_medians(L.t(m), c, S(k).t0, S(k).t1, o.block_s, ...
                                                      o.min_block_samples, o.contact_counts);
        R(k).se = R(k).sd_block / sqrt(R(k).n_block);
        R(k).contact = mean(c >= o.contact_counts);
        R(k).clip0 = mean(L.clip0(m));  R(k).mean_all = mean(c);
    end
end
