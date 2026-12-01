function fig_jam_G_qq(T, A, s, style)
% FIG_JAM_G_QQ  (10) Q-Q of G: each point = the same percentile of G in free flow (x) and in jams (y), as Colantuono et
% al. fig. 3d. On the dashed line both distributions are equal; above it the wall takes more force while the robots
% are jammed. Trials without jam or without free flow are left out. Needs A.state.
% Settings: normalize = true   G / <G> of each trial (same factor on both axes: only the G level of each day goes)
    s = with_defaults(s, struct('normalize', true), 'fig_jam_G_qq');
    if ~isfield(A, 'state'), error('Run the section "Jam / free classification" before this figure.'); end
    pct = [0.5:0.5:99, 99.1:0.1:99.9];  top = 1;
    figure('Name', 'Q-Q of G jam vs free', 'Position', [2 2 11 10]);  ax = gca;  hold on
    for i = find(A.has_G)
        Gb = rmmissing(T(i).G(A.state.samples{i} == 2));  Gc = rmmissing(T(i).G(A.state.samples{i} == 1));
        if numel(Gb) < 2 || numel(Gc) < 2, continue; end
        scale = 1;  if s.normalize, scale = mean(T(i).G, 'omitnan'); end
        qb = prctile(Gb, pct) / scale;  qc = prctile(Gc, pct) / scale;  p = trial_props(style, i);
        plot(ax, qb(:), qc(:), p{:});
        top = max([top; qb(:); qc(:)]);
    end
    plot(ax, [0 top], [0 top], 'k--', 'HandleVisibility', 'off');
    axis(ax, [0 top 0 top]);  axis(ax, 'square');
    if s.normalize, unit = ''; else, unit = ' [\muS]'; end
    xlabel(['quantiles of G, free' unit]);  ylabel(['quantiles of G, jam' unit]);
    style.legend(ax);  style.save('jam_G_quantiles');
end
