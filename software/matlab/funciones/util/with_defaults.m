function s = with_defaults(s, defaults, owner)
% WITH_DEFAULTS  Settings struct S completed with DEFAULTS: every field missing in S takes its default value.
% A field of S that DEFAULTS does not have is probably a typo, so it stops with an error that names OWNER and lists
% the valid settings.
%   s = with_defaults(s, struct('n_bins', 60, 'log_y', true), 'fig_xxx')
    if nargin < 3, owner = 'this function'; end
    if isempty(s), s = struct(); end
    unknown = setdiff(fieldnames(s), fieldnames(defaults));
    if ~isempty(unknown)
        error('%s: unknown setting(s) %s. Valid settings: %s', owner, strjoin(unknown', ', '), ...
              strjoin(fieldnames(defaults)', ', '));
    end
    for f = fieldnames(defaults)'
        if ~isfield(s, f{1}), s.(f{1}) = defaults.(f{1}); end
    end
end
