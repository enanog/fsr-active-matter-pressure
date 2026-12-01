function fig_energy_distribution(T, ~, s, style)
% FIG_ENERGY_DISTRIBUTION  (3) Distribution of the kinetic energy per frame and unit mass, summed over the robots:
% translation N <½ v²>, rotation N <½ k R² ω²> and total [mm²/s²]. Log bins, y = fraction of the frames.
% Settings: n_bins = 60;  diameter_mm = 33 (robot body);  k_inertia = 0.5 (I / m = k R², uniform disc)
    s = with_defaults(s, struct('n_bins', 60, 'diameter_mm', 33, 'k_inertia', 0.5), 'fig_energy_distribution');
    n = numel(T);  E = cell(3, n);
    for i = 1:n
        E{1, i} = T(i).N .* T(i).v2 / 2;
        E{2, i} = T(i).N .* s.k_inertia * (s.diameter_mm / 2) ^ 2 .* T(i).w2 / 2;
        E{3, i} = E{1, i} + E{2, i};
    end
    all_E = vertcat(E{:});  all_E = all_E(all_E > 0);
    edges = logspace(log10(prctile(all_E, 0.1)), log10(prctile(all_E, 99.9)), s.n_bins + 1);
    names = {'translation', 'rotation', 'total'};
    figure('Name', 'Kinetic energy distribution', 'Position', [2 2 17 18]);
    tl = tiledlayout(3, 1, 'TileSpacing', 'compact');
    for p = 1:3
        ax = nexttile(tl);  hold on;  title(names{p});
        for i = 1:n, plot_hist(ax, E{p, i}, edges, 'probability', style, i); end
        set(ax, 'XScale', 'log');
    end
    xlabel(tl, 'E_k / m [mm^2/s^2]');  ylabel(tl, 'fraction of frames');
    style.legend(ax);  style.save('energy_distribution');
end
