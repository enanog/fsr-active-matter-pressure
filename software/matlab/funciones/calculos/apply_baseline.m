function [T, drift] = apply_baseline(T, drift, o)
% APPLY_BASELINE  Subtracts from the measured G and G per frame of every trial a constant baseline (or one per
% stretch) [ADC counts x K]; values under it become 0, NaN stays. The floor changes between trials but stays almost
% constant along each one (it jumps when the setup is touched), so the baseline never follows the signal: that would
% also take away the slow force changes of the jams.
% Settings (o = baseline settings of the panel):
%   mode   = 'trial'    one constant per trial: median of its floor (G_floor_windows, figure 6b)   [default]
%            'segments' one constant per stretch between the times of breaks
%            'none'     G as measured
%   breaks = {'part of a code', [t1 t2 ...]; ...}: times [s after the end of the LED] where the floor steps; they are
%            moved to the time axis of the analysis (t = 0 at T(i).t_start) here, and those before it are ignored
%   manual = {'part of a code', counts; ...}: baseline set by hand, replaces the automatic one in those trials
% drift(i).base = baseline of every floor window [counts] (figure 6b).
    o = with_defaults(o, struct('mode', 'trial', 'breaks', {{}}, 'manual', {{}}), 'apply_baseline');
    if ~any(strcmp(o.mode, {'trial', 'segments', 'none'})), error('baseline mode must be ''trial'', ''segments'' or ''none''.'); end
    for i = find(~arrayfun(@(e) isempty(e.G_measured), T))
        edges = [-Inf Inf];                            % stretches [s after the activation, t_start]
        if strcmp(o.mode, 'segments')
            for q = 1:size(o.breaks, 1)
                if contains(T(i).code, o.breaks{q, 1})
                    b = sort(o.breaks{q, 2}(:))' - T(i).t_start;   % s after the LED -> s after the activation
                    if any(b <= 0)
                        fprintf('%s: break(s) %s s after the LED are before t_start = %g s: ignored\n', ...
                                T(i).code, mat2str(b(b <= 0) + T(i).t_start), T(i).t_start);
                    end
                    edges = [-Inf b(b > 0) Inf];
                end
            end
        end
        level = zeros(1, numel(edges) - 1);
        if ~strcmp(o.mode, 'none')
            for s = 1:numel(level)                     % a stretch without floor (loaded all the time) takes the trial's
                level(s) = median(drift(i).floor(drift(i).t >= edges(s) & drift(i).t < edges(s + 1)), 'omitnan');
                if isnan(level(s)), level(s) = median(drift(i).floor, 'omitnan'); end
            end
            level(isnan(level)) = 0;
        end
        for q = 1:size(o.manual, 1)                    % set by hand wins
            if contains(T(i).code, o.manual{q, 1}), level(:) = o.manual{q, 2}; end
        end
        at = @(tt) reshape(level(min(max(discretize(tt, edges), 1), numel(level))), size(tt));   % baseline at times tt
        drift(i).base = at(drift(i).t);
        g = T(i).G_measured - at(T(i).ts - T(i).offset) * T(i).K;  g(g < 0) = 0;  T(i).G_measured = g;
        if ~isempty(T(i).G_frame_measured)
            g = T(i).G_frame_measured - at(T(i).t) * T(i).K;  g(g < 0) = 0;  T(i).G_frame_measured = g;
        end
        if ~strcmp(o.mode, 'none') || ~isempty(o.manual)
            fprintf('%s: baseline %s counts (%s µS) subtracted\n', T(i).code, mat2str(level, 3), mat2str(level * T(i).K, 3));
        end
    end
end
