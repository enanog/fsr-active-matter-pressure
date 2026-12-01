function fig_V_ccdf(T, ~, s, style)
% FIG_V_CCDF  (2) Tail of the distribution of V: P(V ≥ v), log y.
% Settings: normalize = false   true = V / <V> of each trial (shape only)
    s = with_defaults(s, struct('normalize', false), 'fig_V_ccdf');
    figure('Name', '1 - F(V)');  ax = gca;  hold on
    for i = 1:numel(T)
        v = T(i).V;
        if s.normalize, v = v / mean(v, 'omitnan'); end
        plot_ccdf(ax, v, style, i);
    end
    set(ax, 'YScale', 'log');  ylabel('P(V \geq v)');
    if s.normalize, xlabel('V / \langle V \rangle'); else, xlabel('V [mm/s]'); end
    style.legend(ax);  style.save('V_ccdf');
end
