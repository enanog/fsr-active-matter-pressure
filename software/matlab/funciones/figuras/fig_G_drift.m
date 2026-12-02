function fig_G_drift(T, A, s, style)
% FIG_G_DRIFT  (18) Drift of the no-contact floor of G along each trial, one panel per trial: floor of every window of
% floor_opts.window_s (dots; gaps = windows with the sensor loaded all the time) and the baseline subtracted (dashed).
% Console: floor at the start and at the end, range and windows without floor of every trial.
% Settings: units = 'counts' (ADC counts, independent of K) | 'uS' (x K of each trial)
%           log_y = false;  same_y = false (true = one y range for every panel)
    s = with_defaults(s, struct('units', 'counts', 'log_y', false, 'same_y', false), 'fig_G_drift');
    if ~any(strcmp(s.units, {'counts', 'uS'})), error('fig_G_drift: units must be ''counts'' or ''uS''.'); end
    d = A.drift;  idx = find(A.has_G);
    if isempty(idx), warning('fig_G_drift: no trial with sensor data, figure skipped'); return; end
    names = trial_labels(style.codes);
    new_figure('Drift of the floor of G', [17 4 * ceil(numel(idx) / 2) + 2]);
    tl = tiledlayout('flow', 'TileSpacing', 'compact');
    ax = gobjects(1, numel(idx));
    for q = 1:numel(idx)
        i = idx(q);
        k = 1;  if strcmp(s.units, 'uS'), k = T(i).K; end
        f = d(i).floor * k;  b = d(i).base * k;  tm = d(i).t / 60;
        ax(q) = nexttile(tl);  hold on
        plot(tm, f, '.-', 'Color', style.colors(i, :), 'MarkerSize', 8);
        plot(tm, b, 'k--', 'LineWidth', 1);
        if s.log_y, set(ax(q), 'YScale', 'log'); end
        title(names{i}, 'Color', style.colors(i, :), 'FontSize', 9, 'Interpreter', 'none');
        ok = isfinite(f);  n5 = max(1, round(300 / median(diff(d(i).t))));   % windows in 5 min
        fprintf('%s: floor %.3g -> %.3g %s (first / last 5 min), range %.3g-%.3g, %d of %d windows without floor\n', ...
                style.codes{i}, median(f(find(ok, n5, 'first'))), median(f(find(ok, n5, 'last'))), s.units, ...
                min(f(ok)), max(f(ok)), nnz(~ok), numel(f));
    end
    if s.same_y, linkaxes(ax, 'xy'); else, linkaxes(ax, 'x'); end
    if strcmp(s.units, 'uS'), lab = 'floor of G [\muS]'; else, lab = 'floor of G [ADC counts]'; end
    xlabel(tl, time_axis_label(T));  ylabel(tl, lab);
    title(tl, 'dots = floor per window, dashed = baseline subtracted', 'FontSize', 9);
    style.save('G_drift');
end
