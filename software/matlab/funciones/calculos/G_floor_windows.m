function drift = G_floor_windows(T, o)
% G_FLOOR_WINDOWS  No-contact floor of every trial in windows of o.window_s, in ADC counts, computed straight from the
% ADC of the log (T(i).adc, before any conversion to G and before the baseline). Floor = most frequent value under
% o.cap_counts (bins of 0.01 counts): the level the signal goes back to between contacts; NaN if less than
% o.min_fraction of the window is under the cap (sensor loaded the whole window: a jam). Only the result
% is converted to uS (x K), where a figure or the baseline needs it.
% Settings (o = floor settings of the panel): window_s = 60, cap_counts = 5, min_fraction = 0.1
% drift(i): t = window centres [s after the activation, T(i).t_start], floor [counts], D = length of the record [s];
%           base is filled later by apply_baseline.
    o = with_defaults(o, struct('window_s', 60, 'cap_counts', 5, 'min_fraction', 0.1), 'G_floor_windows');
    n = numel(T);
    drift = struct('t', cell(1, n), 'floor', [], 'base', [], 'D', NaN);
    for i = find(~arrayfun(@(e) isempty(e.adc), T))
        t = T(i).ts - T(i).offset;  D = t(end);
        nb = max(1, floor(D / o.window_s));             % the last, partial window joins the previous one
        win = min(floor(t / o.window_s) + 1, nb);
        counts = T(i).adc;
        drift(i).floor = nan(nb, 1);
        for b = 1:nb
            c = counts(win == b & isfinite(counts));
            c_low = c(c >= 0 & c < o.cap_counts);
            if ~isempty(c_low) && numel(c_low) >= o.min_fraction * numel(c)
                [~, m] = max(histcounts(c_low, 0:0.01:o.cap_counts));
                drift(i).floor(b) = (m - 0.5) * 0.01;  % centre of the most frequent bin
            end
        end
        drift(i).t = ((1:nb)' - 0.5) * o.window_s;  drift(i).D = D;
    end
end
