function [colors, lines, markers] = trial_styles(modes, line_per_mode)
% TRIAL_STYLES  One colour per trial from the family of its mode (dark -> light in the given order), plus line style
% and marker per mode so the modes stay apart in grey-scale prints too.
%   modes = {'AH', 'AL', ...} (one per trial); line_per_mode = true: AH -, HO -., AL --, other :
%   AH counterclockwise = blues, HO clockwise = greens, AL random = reds / oranges, other = greys
    if nargin < 2, line_per_mode = true; end
    keys = {'AH', 'HO', 'AL', 'otro'};
    palette = {[0.03 0.19 0.42; 0.13 0.44 0.71; 0.42 0.68 0.84], ...   % AH: blues
               [0.00 0.33 0.17; 0.17 0.58 0.27; 0.45 0.77 0.46], ...   % HO: greens
               [0.50 0.08 0.02; 0.85 0.28 0.00; 0.99 0.60 0.20], ...   % AL: reds / oranges
               [0.15 0.15 0.15; 0.40 0.40 0.40; 0.65 0.65 0.65]};      % unknown mode: greys
    stroke = {'-', '-.', '--', ':'};  mark = {'o', '^', 's', 'd'};
    n = numel(modes);  colors = zeros(n, 3);  lines = repmat({'-'}, 1, n);  markers = repmat({'o'}, 1, n);
    for m = 1:numel(keys)
        k = find(strcmp(modes, keys{m}));
        if isempty(k), continue; end
        if isscalar(k), f = 0.5; else, f = linspace(0, 1, numel(k)); end
        colors(k, :) = interp1([0 0.5 1], palette{m}, f(:));
        if line_per_mode, lines(k) = stroke(m); end
        markers(k) = mark(m);
    end
end
