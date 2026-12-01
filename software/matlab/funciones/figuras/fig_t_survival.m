function fig_t_survival(T, A, s, style)
% FIG_T_SURVIVAL  (11) P(t ≥ τ), log-log (as Colantuono et al. fig. 1c), one marker per complete episode. Black line:
% P ∝ 1/τ (γ = 2) from the shortest value: a tail falling faster = jams that clear by themselves. Needs A.times
% (section "Times").
% Settings: t_type = 'slow_episodes'  t = duration of every slow episode (Vs < u)
%                    'between_jams'   t = from the start of a jam to the start of the next one
    s = with_defaults(s, struct('t_type', 'slow_episodes'), 'fig_t_survival');
    if ~isfield(A, 'times'), error('Run the section "Times" before this figure.'); end
    if strcmp(s.t_type, 'between_jams'), values = A.times.Ti; else, values = A.times.Tall; end
    figure('Name', 'Survival of t');  ax = gca;  hold on
    for i = 1:numel(T)
        set(plot_ccdf(ax, values{i}, style, i), 'Marker', style.markers{i}, 'MarkerSize', 4);
    end
    x = vertcat(values{:});
    if ~isempty(x), x = [min(x) max(x)];  plot(ax, x, x(1) ./ x, 'k-', 'DisplayName', 'P \propto 1/\tau'); end
    set(ax, 'XScale', 'log', 'YScale', 'log');  xlabel('\tau [s]');  ylabel('P(t \geq \tau)');
    style.legend(ax);  style.save(['t_survival_' s.t_type]);
end
