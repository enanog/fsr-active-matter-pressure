function style = control_trial_style(T, tag, out_dir, saving)
% CONTROL_TRIAL_STYLE  The "style" struct the pressure figures expect, for the trials of control_trials: colour by kind of
% stretch (control_colors, lighter for the 2nd, 3rd ... stretch of the same kind), line style by kind, plain legend below the
% plots, and style.save(name) = save_control_figure([name '__' tag], ...).
    n = numel(T);  style.codes = {T.code};  style.labels = {T.label};
    style.colors = zeros(n, 3);  style.lines = repmat({'-'}, 1, n);  style.markers = repmat({'o'}, 1, n);
    for q = 1:n
        k = find(strcmp({T.kind}, T(q).kind));  r = find(k == q) - 1;     % position among the stretches of its kind
        f = 0.55 * r / max(numel(k) - 1, 1);
        style.colors(q, :) = control_colors(T(q).kind) * (1 - f) + f;
        switch T(q).kind
            case 'running',                      style.lines{q} = '-';
            case {'adding', 'asleep', 'paused'}, style.lines{q} = '--';
            case 'removing',                     style.lines{q} = '-.';
            otherwise,                           style.lines{q} = ':';
        end
    end
    style.legend = @(ax) legend_by_mode(ax, 'en', false, 'south');    % plain legend: the names are not trial codes
    style.save = @(name) save_control_figure([name '__' tag], out_dir, saving);
end
