function jam = jam_threshold(T, o)
% JAM_THRESHOLD  Smoothed speed and jam threshold of every trial. A frame is 'jam' when Vs (V smoothed over
% o.smooth_s) < u and 'free' when Vs > u.
% Settings (o = jam settings of the panel):
%   threshold_type = 'manual' (u = threshold for every trial) | 'relative' (u = threshold_rel x median V of each
%                    trial: the free speed changes between days, with a fixed 0.35 mm/s some trials never jam)
%   threshold = 0.35 [mm/s], threshold_rel = 0.5, smooth_s = 2.5 [s], min_dur_s = 0 [s] (used by classify_jams)
% jam.Vs{i}, jam.Vs_min(i), jam.u(i) [mm/s], jam.text (for titles), jam.smooth_s, jam.min_dur_s
    o = with_defaults(o, struct('threshold_type', 'manual', 'threshold', 0.35, 'threshold_rel', 0.5, ...
                                'smooth_s', 2.5, 'min_dur_s', 0), 'jam_threshold');
    n = numel(T);
    jam.Vs = arrayfun(@(e) movmean(e.V, o.smooth_s, 'omitnan', 'SamplePoints', e.t), T, 'UniformOutput', false);
    jam.Vs_min = cellfun(@min, jam.Vs);
    switch o.threshold_type
        case 'manual',   jam.u = repmat(o.threshold, 1, n);  jam.text = sprintf('%.2f mm/s', o.threshold);
        case 'relative', jam.u = o.threshold_rel * arrayfun(@(e) median(e.V, 'omitnan'), T);
                         jam.text = sprintf('%.2f × median V', o.threshold_rel);
        otherwise,       error('threshold_type must be ''manual'' or ''relative''.');
    end
    jam.smooth_s = o.smooth_s;  jam.min_dur_s = o.min_dur_s;
end
