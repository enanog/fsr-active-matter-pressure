function fig_control_pulses(L, PS, s, style)
% FIG_CONTROL_PULSES  One panel per LED pulse: floor (median of the no-contact samples of every s.bin_s) from s.pre_s before
% to s.post_s after the start of the pulse. Grey band = LED on (button pressed). Red segments = floor before and after
% (the windows of pulse_steps). Bins where more than 20 % of the samples are contact are marked with a cross on the
% top edge (there the level is not the floor).
% Settings: pre_s = 60, post_s = 90, bin_s = 2, ylim = [0 0.08] [counts]
    s = with_defaults(s, struct('pre_s', 60, 'post_s', 90, 'bin_s', 2, 'ylim', [0 0.08]), 'fig_control_pulses');
    new_figure('control_pulses', [30 18]);
    tl = tiledlayout('flow', 'TileSpacing', 'compact', 'Padding', 'compact');
    for k = 1:size(L.pulses, 1)
        ax = nexttile;  hold(ax, 'on');
        a = L.pulses(k, 1);  e = L.pulses(k, 2);
        ed = (a - s.pre_s):s.bin_s:(a + s.post_s);  y = nan(numel(ed) - 1, 1);  cx = false(numel(ed) - 1, 1);
        for i = 1:numel(ed) - 1
            x = L.adc(L.t >= ed(i) & L.t < ed(i + 1));
            if numel(x) < 5, continue; end
            cx(i) = mean(x >= 0.5) > 0.2;  x = x(x < 0.5);
            if ~isempty(x), y(i) = median(x); end
        end
        xc = ed(1:end - 1) + s.bin_s / 2 - a;
        patch(ax, [0 e - a e - a 0], s.ylim([1 1 2 2]), [0.8 0.8 0.8], 'EdgeColor', 'none');
        plot(ax, xc, y, '-', 'Color', [0.1 0.3 0.7]);
        plot(ax, xc(cx), repmat(s.ylim(2) * 0.97, nnz(cx), 1), 'x', 'Color', [0.8 0.1 0.1], 'MarkerSize', 4);
        if isfinite(PS(k).pre),  plot(ax, [-min(63, a), -3], [PS(k).pre PS(k).pre], 'r-', 'LineWidth', 2); end
        if isfinite(PS(k).post), plot(ax, [e - a + 3, e - a + 63], [PS(k).post PS(k).post], 'r-', 'LineWidth', 2); end
        ylim(ax, s.ylim);  xlim(ax, [-s.pre_s s.post_s]);
        if PS(k).step, tag = ' STEP'; elseif PS(k).contaminated, tag = ' (contact)'; else, tag = ''; end
        title(ax, sprintf('%d  t = %.0f s  d = %+.4f  z = %+.1f%s', k, a, PS(k).d, PS(k).z, tag), 'FontSize', 9);
    end
    xlabel(tl, 't - start of the LED pulse [s]');  ylabel(tl, 'no-contact floor [counts]');
    style.save('control_pulses');
end
