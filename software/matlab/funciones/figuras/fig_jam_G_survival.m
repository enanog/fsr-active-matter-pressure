function fig_jam_G_survival(T, A, s, style)
% FIG_JAM_G_SURVIVAL  (9) P(G ≥ g) in free flow (left) and in jams (right), log-log, only g above the contact floor of
% each trial. Needs A.state (section "Jam / free classification").
% Console: <G_c> / <G_b> of every trial (over every sample) and % without contact in each state.
% Settings: normalize = false      true = G / <G> of each trial (dimensionless, as f_b and f_c in Colantuono et al. fig. 3)
%           contact_only = true   true = P over the samples with contact of the state (starts at 1); false = over every
%                                 sample of the state (starts at the fraction with contact)
    s = with_defaults(s, struct('normalize', false, 'contact_only', true), 'fig_jam_G_survival');
    if ~isfield(A, 'state'), error('Run the section "Jam / free classification" before this figure.'); end
    figure('Name', 'P(G) free vs jam', 'Position', [2 2 17 8]);
    tl = tiledlayout(1, 2, 'TileSpacing', 'compact');
    ax = [nexttile(tl), nexttile(tl)];  hold(ax(1), 'on');  hold(ax(2), 'on');
    for i = find(A.has_G)
        scale = 1;  if s.normalize, scale = mean(T(i).G, 'omitnan'); end
        Gb = T(i).G(A.state.samples{i} == 2) / scale;  Gc = T(i).G(A.state.samples{i} == 1) / scale;
        fl = A.G_floor(i) / scale;
        fprintf('%s: <G_c> / <G_b> = %.2f (%.0f s in jam); without contact: free %.1f %%, jam %.1f %%\n', style.codes{i}, ...
                mean(Gc, 'omitnan') / mean(Gb, 'omitnan'), nnz(isfinite(Gc)) * T(i).step, ...
                100 * mean(Gb(isfinite(Gb)) < fl), 100 * mean(Gc(isfinite(Gc)) < fl));
        if s.contact_only, Gb = Gb(Gb >= fl);  Gc = Gc(Gc >= fl); end
        plot_ccdf(ax(1), Gb, style, i, fl);
        plot_ccdf(ax(2), Gc, style, i, fl);
    end
    set(ax, 'XScale', 'log', 'YScale', 'log', 'XTick', 10.^(-15:5));  linkaxes(ax, 'xy');   % a label every decade
    title(ax(1), 'free');  title(ax(2), 'jam');
    if s.contact_only, ylabel(ax(1), 'P(G \geq g | contact)'); else, ylabel(ax(1), 'P(G \geq g)'); end
    if s.normalize, xlabel(tl, 'g = G / \langle G \rangle'); else, xlabel(tl, 'g [\muS]'); end
    style.legend(ax(1));  style.save('jam_G_survival');
end
