function set_figure_defaults(docked)
% SET_FIGURE_DEFAULTS  Look of every figure: white background (also with the dark MATLAB theme), size in cm, grid,
% outward ticks, no legend box, legend text as typed (no TeX). DOCKED (default true): every new figure opens as a tab
% of the same docked group; false = floating windows of the size each figure asks for.
    if nargin < 1, docked = true; end
    if exist('theme', 'file'), set(groot, 'defaultFigureCreateFcn', @(f, ~) theme(f, 'light')); end
    set(groot, 'defaultFigureColor', 'w', 'defaultFigureUnits', 'centimeters', 'defaultFigurePosition', [2 2 17 9], ...
        'defaultAxesFontSize', 10, 'defaultAxesTickDir', 'out', 'defaultAxesBox', 'off', ...
        'defaultAxesXGrid', 'on', 'defaultAxesYGrid', 'on', 'defaultLineLineWidth', 1.3, ...
        'defaultLegendBox', 'off', 'defaultLegendInterpreter', 'none', 'defaultLegendLocation', 'northeast');
    if docked, set(groot, 'defaultFigureWindowStyle', 'docked'); else, set(groot, 'defaultFigureWindowStyle', 'normal'); end
end
