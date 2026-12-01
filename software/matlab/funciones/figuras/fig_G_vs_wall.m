function fig_G_vs_wall(T, A, s, style)
% FIG_G_VS_WALL  (14) G vs number of robots at the wall, frame by frame. Top: mean G of the frames with each number of
% robots at the wall (log y); bottom: fraction of those frames with G ≥ s.floor_counts ADC counts x K (own floor, above
% the baseline: with the shared floor near 0 almost every frame counts as contact and the fraction is ~1). Console: Spearman ρ
% between robots at the wall and G (successive frames are correlated: a small |ρ| can be chance).
% Settings: min_frames = 50     numbers of robots at the wall seen in fewer frames are not drawn
%           floor_counts = 0.5  contact floor of the bottom panel [ADC counts above the baseline]
    s = with_defaults(s, struct('min_frames', 50, 'floor_counts', 0.5), 'fig_G_vs_wall');
    figure('Name', 'G vs robots at the wall', 'Position', [2 2 17 14]);
    tl = tiledlayout(2, 1, 'TileSpacing', 'compact');
    ax = [nexttile(tl), nexttile(tl)];  hold(ax(1), 'on');  hold(ax(2), 'on');
    for i = find(A.has_G)
        nw = A.n_wall{i};  g = T(i).G_frame;  ok = isfinite(nw) & isfinite(g);
        k = unique(nw(ok));  frames = arrayfun(@(v) nnz(ok & nw == v), k);  k = k(frames >= s.min_frames);
        if isempty(k), continue; end
        mean_G = arrayfun(@(v) mean(g(ok & nw == v)), k);  contact = arrayfun(@(v) mean(g(ok & nw == v) >= s.floor_counts * T(i).K), k);
        p = trial_props(style, i);
        plot(ax(1), k, mean_G, p{:}, 'Marker', style.markers{i});
        plot(ax(2), k, contact, p{:}, 'Marker', style.markers{i}, 'HandleVisibility', 'off');
        fprintf('%s: Spearman ρ(robots at the wall, G) = %.2f\n', style.codes{i}, corr(nw(ok), g(ok), 'Type', 'Spearman'));
    end
    set(ax(1), 'YScale', 'log');  ylim(ax(2), [0 1]);  linkaxes(ax, 'x');
    ylabel(ax(1), 'mean G [\muS]');  ylabel(ax(2), sprintf('fraction with G \\geq %g counts', s.floor_counts));  xlabel(tl, A.wall_label);
    style.legend(ax(1));  style.save('G_vs_wall_robots');
end
