function fig_control_series(L, S, R, W, s, style)
% FIG_CONTROL_SERIES  The whole control run: ADC [counts] vs time with the 14 LED pulses (numbered dashed lines), the
% stretches shaded by kind (grey empty, blue static robots, red running, yellow omitted, green removing), the floor by
% window (W = G_floor_windows, black dots) and the floor of every stretch (mode, coloured bars). Top: log axis (floor and
% contacts). Bottom: linear zoom on the floor. Right axes = G [uS] = counts x s.K (R_FEEDBACK of the run).
% Settings: K = 0.4281 uS/count (R_FEEDBACK = 10 kOhm), log_ylim = [1e-3 300], lin_ylim = [0 0.1], step = 1 (plot every
%           step-th sample)
    s = with_defaults(s, struct('K', 3.3e6 / (1023 * 0.7534 * 10000), 'log_ylim', [1e-3 300], 'lin_ylim', [0 0.1], 'step', 1), 'fig_control_series');
    new_figure('control_series', [26 15]);
    tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    idx = 1:s.step:numel(L.t);
    for p = 1:2
        ax = nexttile;  hold(ax, 'on');  yyaxis(ax, 'left');
        if p == 1, yl = s.log_ylim; ax.YScale = 'log'; else, yl = s.lin_ylim; end
        sc = ax.YScale;                                                     % the right axis gets the same scale
        ylim(ax, yl);  xlim(ax, [0 L.t(end)] / 60);
        for k = 1:numel(S)                                                  % shaded stretches
            c = control_colors(S(k).kind);
            patch(ax, [S(k).t_a S(k).t_b S(k).t_b S(k).t_a] / 60, yl([1 1 2 2]), c, 'FaceAlpha', 0.15, ...
                'EdgeColor', 'none', 'HandleVisibility', 'off');
            if p == 1, ty = yl(2) / 1.6; else, ty = yl(2) * 0.95; end
            text(ax, (S(k).t_a + S(k).t_b) / 120, ty, num2str(k), 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', c * 0.7);
        end
        h1 = plot(ax, L.t(idx) / 60, max(L.adc(idx), yl(1)), '-', 'Color', [0.55 0.7 0.9], 'LineWidth', 0.5);
        h2 = plot(ax, W.t / 60, max(W.floor, yl(1)), 'k.-', 'MarkerSize', 8, 'LineWidth', 0.8);
        for k = 1:numel(R)                                                  % floor of each stretch
            if isfinite(R(k).mode)
                h3 = plot(ax, [S(k).t0 S(k).t1] / 60, [R(k).mode R(k).mode], '-', 'Color', control_colors(S(k).kind), 'LineWidth', 3);
            end
        end
        if p == 1, yline(ax, 0.5, ':', 'contact 0.5', 'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off'); end
        for k = 1:size(L.pulses, 1)                                         % LED pulses
            xline(ax, L.pulses(k, 1) / 60, '--', num2str(k), 'Color', [0.3 0.3 0.3], 'LabelVerticalAlignment', 'bottom', ...
                'FontSize', 8, 'HandleVisibility', 'off');
        end
        ylabel(ax, 'ADC [counts]');
        yyaxis(ax, 'right');  ax.YScale = sc;  ylim(ax, yl * s.K);  ylabel(ax, 'G [\muS]');
        ax.YAxis(1).Color = 'k';  ax.YAxis(2).Color = 'k';  yyaxis(ax, 'left');
        if p == 1
            title(ax, 'Control run (sensor only): ADC and G, log scale');
            legend(ax, [h1 h2 h3], {'ADC', 'floor per window', 'floor of each stretch (mode)'}, 'Location', 'northeast');
        else
            title(ax, 'Zoom on the floor, linear scale');  xlabel(ax, 't [min]');
        end
    end
    style.save('control_series');
end
