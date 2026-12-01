function fig_V_distribution(T, A, s, style)
% FIG_V_DISTRIBUTION  (1) Distribution of the mean speed V of every trial; dotted line = jam threshold.
% Settings: n_bins = 60
%           log_x  = true   log bins and axis, y = fraction of the time in each bin (shows the jam peak at ~0.1 mm/s
%                           and the free peak at ~1 mm/s); false = linear bins, y = density [s/mm]
    s = with_defaults(s, struct('n_bins', 60, 'log_x', true), 'fig_V_distribution');
    V = vertcat(T.V);  V = V(V > 0 & isfinite(V));
    if s.log_x
        edges = logspace(log10(prctile(V, 0.1)), log10(max(V)), s.n_bins + 1);  normalization = 'probability';
    else
        edges = linspace(0, max(V), s.n_bins + 1);  normalization = 'pdf';
    end
    figure('Name', 'Distribution of V');  ax = gca;  hold on
    for i = 1:numel(T), plot_hist(ax, T(i).V, edges, normalization, style, i); end
    xline(A.jam.u(1), ':', 'HandleVisibility', 'off');
    if s.log_x, set(ax, 'XScale', 'log');  ylabel('fraction of time'); else, ylabel('P(V) [s/mm]'); end
    xlabel('V [mm/s]');  style.legend(ax);  style.save('V_distribution');
end
