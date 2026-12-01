function p = trial_props(style, i)
% TRIAL_PROPS  Plot properties of trial i: its colour, line style, Tag (= code, read by the legend) and legend name.
%   p = trial_props(style, i);  plot(x, y, p{:});
    p = {'Color', style.colors(i, :), 'LineStyle', style.lines{i}, 'Tag', style.codes{i}, 'DisplayName', style.labels{i}};
end
