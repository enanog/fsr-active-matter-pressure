function x = delta_G(G, L, stride)
% DELTA_G  Increments ΔG = G(t + ΔT) - G(t), ΔT = L grid steps, without NaN.
%   stride = 'dT'   t advances ΔT at a time: G(t0 + ΔT) - G(t0), G(t0 + 2ΔT) - G(t0 + ΔT), ... (non-overlapping;
%                   about N/L values)
%            'grid' t advances one grid step: every t of the record (overlapping; N - L values). It is the union of the
%                   L possible starting points of 'dT', so it uses all the data.
    if nargin < 3, stride = 'grid'; end
    L = max(round(L), 1);
    switch stride
        case 'dT',   x = diff(G(1:L:end));
        case 'grid', x = G(L + 1:end) - G(1:end - L);
        otherwise,   error('delta_G: stride must be ''dT'' or ''grid''.');
    end
    x = x(isfinite(x));
end
