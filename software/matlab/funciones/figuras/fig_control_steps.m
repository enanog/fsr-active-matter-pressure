function fig_control_steps(L, PS, SC, s, style)
% FIG_CONTROL_STEPS  Is the floor step at the LED button? Top: scan of the floor (after - before, windows of floor_scan)
% against time, grey dashed lines = LED pulses, red circles = the largest steps found without looking at the pulses
% (open circle = contact on a side). Bottom: change of the floor at every pulse (pulse_steps) with +-3 standard errors; red
% = step, grey = contaminated by contact (not a floor measurement), blue = clean and no step. Dotted lines = +-min_step.
% Settings: min_step = 0.005 [counts]
    s = with_defaults(s, struct('min_step', 0.005), 'fig_control_steps');
    new_figure('control_steps', [22 13]);
    tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    ax = nexttile;  hold(ax, 'on');
    plot(ax, SC.t / 60, SC.d, '-', 'Color', [0.1 0.3 0.7]);
    for k = 1:size(L.pulses, 1), xline(ax, L.pulses(k, 1) / 60, '--', num2str(k), 'Color', [0.5 0.5 0.5], 'FontSize', 8, 'LabelVerticalAlignment', 'bottom'); end
    for j = 1:numel(SC.peaks)
        P = SC.peaks(j);
        if P.contaminated, fc = 'none'; else, fc = [0.85 0.1 0.1]; end
        plot(ax, P.t / 60, P.d, 'o', 'MarkerEdgeColor', [0.85 0.1 0.1], 'MarkerFaceColor', fc, 'MarkerSize', 7);
    end
    yline(ax, 0, 'k-');  ylabel(ax, 'floor after - before [counts]');  xlabel(ax, 't [min]');  xlim(ax, [0 L.t(end)] / 60);
    title(ax, 'Scan of the no-contact floor (60 s after minus 60 s before)');
    ax = nexttile;  hold(ax, 'on');
    k = [PS.k];  d = [PS.d];  se = 3 * sqrt([PS.se_pre].^2 + [PS.se_post].^2);
    col = repmat([0.1 0.3 0.7], numel(k), 1);
    col([PS.contaminated], :) = repmat([0.6 0.6 0.6], nnz([PS.contaminated]), 1);
    col([PS.step], :) = repmat([0.85 0.1 0.1], nnz([PS.step]), 1);
    bar(ax, k, d, 'FaceColor', 'flat', 'CData', col);
    errorbar(ax, k, d, se, 'k.', 'CapSize', 4);
    yline(ax, s.min_step, ':');  yline(ax, -s.min_step, ':');
    xlabel(ax, 'LED pulse');  ylabel(ax, 'd = after - before [counts]');  ax.XTick = k;
    title(ax, 'Change of the floor at each LED pulse (red = step, grey = contact, blue = clean)');
    style.save('control_steps');
end
