function [T, G_floor] = apply_contact_floor(T, o)
% APPLY_CONTACT_FLOOR  Sets T(i).G and T(i).G_frame (the G every figure uses) from the measured ones, after the
% baseline, and the contact floor of every trial: G_floor(i) = max(o.floor_counts, 0.005) ADC counts x K [uS]. 0.005
% counts = resolution of the baseline (half a bin of the floor histogram, G_floor_windows): less above it is the same as
% 0 (with floor_counts = 0 the log axes would reach float residues of ~1e-13 uS). Below it = no
% contact: left as measured and kept out of log axes by the figures (o.below_floor = 'exclude') or set to 0 ('zero').
% Settings (o = G settings of the panel): floor_counts = 0.5, below_floor = 'exclude'
    o = with_defaults(o, struct('floor_counts', 0.5, 'below_floor', 'exclude'), 'apply_contact_floor');
    floor_counts = max(o.floor_counts, 0.005);         % resolution of the baseline [counts]
    G_floor = floor_counts * [T.K];
    for i = 1:numel(T)
        T(i).G = T(i).G_measured;  T(i).G_frame = T(i).G_frame_measured;
        g = T(i).G(isfinite(T(i).G));
        if isempty(g), continue; end
        fprintf('%s: G floor %.3g µS (%g counts x %.4f µS/count); %.1f %% of the samples below it (no contact)\n', ...
                T(i).code, G_floor(i), floor_counts, T(i).K, 100 * mean(g < G_floor(i)));
        if strcmp(o.below_floor, 'zero')               % NaN (outside the analysed spans) stays NaN
            T(i).G(T(i).G < G_floor(i)) = 0;  T(i).G_frame(T(i).G_frame < G_floor(i)) = 0;
        end
    end
end
