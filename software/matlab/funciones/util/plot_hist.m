function plot_hist(ax, x, edges, normalization, style, i)
% PLOT_HIST  Histogram of the values x of trial i as a stairs line ('pdf' = density, 'probability' = fraction of the
% values in each bin), in the colour and line style of the trial.
    histogram(ax, x, edges, 'Normalization', normalization, 'DisplayStyle', 'stairs', 'LineWidth', 1.3, ...
              'EdgeColor', style.colors(i, :), 'LineStyle', style.lines{i}, 'Tag', style.codes{i}, 'DisplayName', style.labels{i});
end
