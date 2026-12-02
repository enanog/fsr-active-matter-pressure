function fig_G_floor(T, A, s, style)
% FIG_G_FLOOR  (6b) No-contact floor of G [ADC counts, as measured] along each trial (left) and between trials
% (right: dot = median, bar = p10-p90 along the trial, x = baseline subtracted). Dots far apart with short bars = the
% floor changes between trials, not along them. Console: floor of every trial and % of the variance between trials.
% Settings: log_y = true
    s = with_defaults(s, struct('log_y', true), 'fig_G_floor');
    d = A.drift;  idx = find(A.has_G);
    new_figure('No-contact floor of G', [17 10]);
    tl = tiledlayout(1, 3, 'TileSpacing', 'compact');
    ax1 = nexttile(tl, [1 2]);  hold on
    for i = idx
        p = trial_props(style, i);
        plot(ax1, d(i).t / 60, d(i).floor, p{:}, 'Marker', '.');
    end
    xlabel(ax1, time_axis_label(T));  ylabel(ax1, 'floor of G [ADC counts]');
    ax2 = nexttile(tl);  hold on
    for q = 1:numel(idx)
        i = idx(q);  f = d(i).floor(isfinite(d(i).floor));
        plot(ax2, [q q], prctile(f, [10 90]), 'Color', style.colors(i, :), 'LineWidth', 4);
        plot(ax2, q, median(f), 'ko', 'MarkerFaceColor', style.colors(i, :));
        plot(ax2, q, median(d(i).base), 'kx');
        fprintf('%s: floor %.3f counts (p10-p90 %.3f-%.3f), baseline %.3f\n', style.codes{i}, median(f), ...
                prctile(f, [10 90]), median(d(i).base));
    end
    m = arrayfun(@(i) mean(log10(d(i).floor), 'omitnan'), idx);  w = arrayfun(@(i) var(log10(d(i).floor), 1, 'omitnan'), idx);
    fprintf('log10(floor): %.0f %% of the variance is between trials\n', 100 * var(m, 1) / (var(m, 1) + mean(w)));
    % date and time on the ticks: the legend names repeat when every trial has the same mode and number of robots
    set(ax2, 'XTick', 1:numel(idx), 'XTickLabel', trial_labels(style.codes(idx)), 'TickLabelInterpreter', 'none', ...
             'XTickLabelRotation', 45);
    xlim(ax2, [0.5 numel(idx) + 0.5]);
    f = vertcat(d(idx).floor);  f = f(isfinite(f) & f > 0);
    if s.log_y
        set([ax1 ax2], 'YScale', 'log');
        if ~isempty(f), ylim(ax1, [min(f) / 2, max(f) * 2]); end   % margin: a constant floor at the minimum was on the edge
    elseif ~isempty(f)
        ylim(ax1, [0, max(f) * 1.1]);
    end
    linkaxes([ax1 ax2], 'y');  style.legend(ax1);  style.save('G_floor');
end
