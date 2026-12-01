function fig_burst_survival(T, A, ~, style)
% FIG_BURST_SURVIVAL  (12) P(T_b ≥ τ) of the burst duration (complete free stretch between two jams), log y, one marker
% per burst. Needs A.times (section "Times"). Console: number of bursts and <T_b> of every trial.
    figure('Name', 'Burst duration');  ax = gca;  hold on
    for i = 1:numel(T)
        x = A.times.Tb{i};
        set(plot_ccdf(ax, x, style, i), 'Marker', style.markers{i}, 'MarkerSize', 4);
        fprintf('%s: %d bursts, <T_b> = %.1f s\n', style.codes{i}, numel(x), mean(x));
    end
    set(ax, 'YScale', 'log');  xlabel('\tau [s]');  ylabel('P(T_b \geq \tau)');
    style.legend(ax);  style.save('burst_duration_survival');
end
