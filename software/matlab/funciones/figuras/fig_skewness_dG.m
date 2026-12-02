function fig_skewness_dG(~, A, s, style)
% FIG_SKEWNESS_DG  (6) Skewness of ΔG = G(t + ΔT) - G(t) vs ΔT (dG_opts.stride: t advances ΔT or one grid step). Dotted = ΔT of maximum skewness, dashed = ΔT set by
% hand (the two windows of figure 7). At long ΔT (more than ~D/10) a few events near the start or the end of each
% trial decide the curve: it does not have to go to 0 there.
    with_defaults(s, struct(), 'fig_skewness_dG');
    new_figure('Skewness of Delta G');  ax = gca;  hold on
    for i = find(A.has_G)
        p = trial_props(style, i);
        plot(ax, A.asym.dT, A.asym.s(i, :), p{:});
    end
    if A.dG.log, set(ax, 'XScale', 'log'); end
    last = find(any(isfinite(A.asym.s), 1), 1, 'last');   % with stride 'dT' the curves end at ΔT ~ D / min_n
    if isempty(last), last = numel(A.asym.dT); end
    xlim(ax, A.asym.dT([1 last]));                      % no empty decade before the first ΔT (one sensor step)
    yline(0, 'HandleVisibility', 'off');
    xline(A.dT_max, ':', 'max', 'HandleVisibility', 'off');
    xline(A.dG.manual, '--', 'manual', 'HandleVisibility', 'off');
    xlabel('\DeltaT [s]');  ylabel('skewness of \DeltaG');  style.legend(ax);  style.save('dG_skewness_vs_dT');
end
