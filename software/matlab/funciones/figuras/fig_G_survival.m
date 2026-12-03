function fig_G_survival(T, A, s, style)
% FIG_G_SURVIVAL  (5) Survival function of G, only g above the contact floor of each trial.
% Settings: contact_only = true   true = P(G ≥ g | contact): P over the samples with contact (starts at 1); false = P
%                                 over every sample (starts at the fraction with contact). Console: % without contact.
%           log_x = false         true = log x axis (a distribution that goes from the floor to the contacts)
    s = with_defaults(s, struct('contact_only', true, 'log_x', false), 'fig_G_survival');
    new_figure('Survival function of G');  ax = gca;  hold on
    for i = find(A.has_G)
        g = T(i).G(isfinite(T(i).G));  c = g >= A.G_floor(i);
        fprintf('%s: %.1f %% of the samples without contact (G < %.2g µS)\n', style.codes{i}, 100 * mean(~c), A.G_floor(i));
        if s.contact_only, g = g(c); end
        plot_ccdf(ax, g, style, i, A.G_floor(i));
    end
    set(ax, 'YScale', 'log');  xlabel('g [\muS]');
    if s.log_x, set(ax, 'XScale', 'log'); end
    if s.contact_only, ylabel('P(G \geq g | contact)'); else, ylabel('P(G \geq g)'); end
    style.legend(ax);  style.save('G_survival');
end
