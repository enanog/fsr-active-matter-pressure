function h = plot_ccdf(ax, x, style, i, x_min)
% PLOT_CCDF  Survival function P(X ≥ x) of the finite values of x, as a line in the style of trial i. Only x ≥ x_min
% is drawn (P is still over every value). h = gobjects(0) (empty) if x has no finite value.
    if nargin < 5, x_min = -Inf; end
    h = gobjects(0);
    x = sort(x(isfinite(x)));  if isempty(x), return; end
    P = (numel(x):-1:1)' / numel(x);  k = x >= x_min;  p = trial_props(style, i);
    h = plot(ax, x(k), P(k), p{:});
end
