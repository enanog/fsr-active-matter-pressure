function fig_V_time(T, A, s, style)
% FIG_V_TIME  (16) Mean speed of the robots vs time from the end of the LED, smoothed; dotted = jam threshold. A video
% gap is left as a break in the curve.
% Settings: smooth_s = 30 [s] moving average (0 = raw: one point per frame, very noisy)
    s = with_defaults(s, struct('smooth_s', 30), 'fig_V_time');
    figure('Name', 'V(t)', 'Position', [2 2 17 10]);  ax = gca;  hold on
    for i = 1:numel(T)
        t = T(i).t;  v = T(i).V;
        if s.smooth_s > 0, v = movmean(v, s.smooth_s, 'omitnan', 'SamplePoints', t); end
        v([false; diff(t) > 2 * median(diff(t))]) = NaN;   % first frame after a video gap: breaks the line
        p = trial_props(style, i);
        plot(ax, t / 60, v, p{:});
    end
    for u = unique(A.jam.u), yline(u, ':', 'HandleVisibility', 'off'); end
    ylim([0 inf]);  xlabel('t after the LED [min]');  ylabel('V [mm/s]');
    style.legend(ax);  style.save('V_vs_time');
end
