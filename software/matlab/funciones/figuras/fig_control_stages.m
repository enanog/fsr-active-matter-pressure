function fig_control_stages(S, R, s, style)
% FIG_CONTROL_STAGES  Floor of every stretch of the protocol. Top: median of the no-contact samples (dot) with its 10 - 90
% percentile range and the mode (black dash); coloured by kind, omitted stretches hollow. Dotted lines = empty start and
% empty end. Middle: % of samples >= 0.5 counts (contact). Bottom: % of conversions NOT clipped at 0 (what the row
% average is made of: the floor is the part of the noise that survives the clipping).
% Settings: contact_counts = 0.5 (only for the label)
    s = with_defaults(s, struct('contact_counts', 0.5), 'fig_control_stages');
    new_figure('control_stages', [20 14]);
    tiledlayout(3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    k = [R.k];
    ax = nexttile;  hold(ax, 'on');
    errorbar(ax, k, [R.med], [R.med] - [R.p10], [R.p90] - [R.med], 'LineStyle', 'none', 'Color', [0.5 0.5 0.5], 'CapSize', 4);
    for i = k
        c = control_colors(R(i).kind);
        if R(i).omit, fc = 'none'; else, fc = c; end
        plot(ax, i, R(i).med, 'o', 'MarkerFaceColor', fc, 'MarkerEdgeColor', c, 'MarkerSize', 7);
    end
    plot(ax, k, [R.mode], '_k', 'MarkerSize', 14, 'LineWidth', 1.5);
    yline(ax, R(1).med, ':', 'empty start', 'LabelHorizontalAlignment', 'right');
    yline(ax, R(end).med, ':', 'empty end', 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
    ylabel(ax, 'floor [counts]');  title(ax, 'No-contact floor per stretch (dot = median, bar = p10-p90, dash = mode)');
    xlim(ax, [0.5 numel(R) + 0.5]);  ax.XTick = k;  ax.XTickLabel = [];
    ax = nexttile;  bar(ax, k, 100 * [R.contact], 'FaceColor', 'flat', 'CData', cell2mat(arrayfun(@(r) control_colors(r.kind), R', 'UniformOutput', false)));
    ylabel(ax, sprintf('samples >= %g counts [%%]', s.contact_counts));  xlim(ax, [0.5 numel(R) + 0.5]);  ax.XTick = k;  ax.XTickLabel = [];
    ax = nexttile;  bar(ax, k, 100 * (1 - [R.clip0]), 'FaceColor', 'flat', 'CData', cell2mat(arrayfun(@(r) control_colors(r.kind), R', 'UniformOutput', false)));
    ylabel(ax, 'conversions not clipped [%]');  xlim(ax, [0.5 numel(R) + 0.5]);  ax.XTick = k;  ax.XTickLabel = {S.short};
    ax.XTickLabelRotation = 35;
    style.save('control_stages');
end
