function fig_dG_histogram(T, A, s, style)
% FIG_DG_HISTOGRAM  (7) Histogram of ΔG at the ΔT of maximum skewness (top) and at the ΔT set by hand (bottom); log y
% shows the heavy tails, where the skewness comes from. Console: skewness and σ of every trial.
% Settings: n_bins = 60
    s = with_defaults(s, struct('n_bins', 60), 'fig_dG_histogram');
    windows = [A.dT_max, A.dG.manual];  idx = find(A.has_G);
    stride = 'grid';  if isfield(A.dG, 'stride'), stride = A.dG.stride; end   % same default as skewness_sweep
    new_figure('Histogram of Delta G', [17 14]);
    tl = tiledlayout(2, 1, 'TileSpacing', 'compact');
    for p = 1:2
        D = cell(1, numel(T));
        for i = idx
            D{i} = delta_G(T(i).G, windows(p) / T(i).step, stride);   % same increments as figure 6
            fprintf('ΔT = %.2f s, %s: skewness %.2f, σ = %.3g µS\n', windows(p), style.codes{i}, skewness(D{i}, 0), std(D{i}));
        end
        lim = prctile(abs(vertcat(D{idx})), 99.9);
        ax = nexttile(tl);  hold on;  title(sprintf('\\DeltaT = %.2f s', windows(p)));
        for i = idx, plot_hist(ax, D{i}, linspace(-lim, lim, s.n_bins + 1), 'pdf', style, i); end
        set(ax, 'YScale', 'log');
    end
    xlabel(tl, '\DeltaG [\muS]');  ylabel(tl, 'density [1/\muS]');
    style.legend(ax);  style.save('dG_histogram');
end
