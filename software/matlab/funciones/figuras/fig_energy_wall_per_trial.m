function fig_energy_wall_per_trial(T, A, s, style)
% FIG_ENERGY_WALL_PER_TRIAL  (13) One value per trial: <E_rot> / <E_tr> (top; each energy averaged over every frame,
% as figure 3) and mean number of robots at the wall (bottom; criterion of wall_opts). Console: both values.
% Settings: diameter_mm = 33 (robot body);  k_inertia = 0.5 (I / m = k R², uniform disc)
    s = with_defaults(s, struct('diameter_mm', 33, 'k_inertia', 0.5), 'fig_energy_wall_per_trial');
    n = numel(T);  ratio = nan(1, n);  wall = nan(1, n);
    for i = 1:n
        ratio(i) = s.k_inertia * (s.diameter_mm / 2) ^ 2 * mean(T(i).N .* T(i).w2, 'omitnan') / mean(T(i).N .* T(i).v2, 'omitnan');
        wall(i) = mean(A.n_wall{i}, 'omitnan');
        fprintf('%s: <E_rot> / <E_tr> = %.2f, %s %.1f\n', style.codes{i}, ratio(i), A.wall_label, wall(i));
    end
    figure('Name', 'Energy ratio and robots at the wall', 'Position', [2 2 17 14]);
    tl = tiledlayout(2, 1, 'TileSpacing', 'compact');
    values = {ratio, wall};  names = {'\langle E_{rot} \rangle / \langle E_{tr} \rangle', A.wall_label};
    for p = 1:2
        ax = nexttile(tl);  hold on
        for i = 1:n, plot(ax, i, values{p}(i), style.markers{i}, 'MarkerSize', 8, 'MarkerFaceColor', style.colors(i, :), 'Color', style.colors(i, :)); end
        ylabel(ax, names{p});  xlim(ax, [0.5 n + 0.5]);
        set(ax, 'XTick', 1:n, 'XTickLabel', style.labels, 'TickLabelInterpreter', 'none', 'XTickLabelRotation', 30);
    end
    style.save('energy_ratio_wall_per_trial');
end
