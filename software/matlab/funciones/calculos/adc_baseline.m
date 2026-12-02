function [T, drift] = adc_baseline(T, drift, o)
% ADC_BASELINE  First step on the ADC: T(i).counts and T(i).counts_frame = ADC as read [counts] minus a constant
% baseline per trial (or per stretch) [counts]; values under it become 0, NaN stays. Nothing here uses K: the
% baseline comes from the no-contact floor of G_floor_windows, which is already in ADC counts. The baseline never
% follows the signal: that would also take away the slow force changes of the jams.
% Settings (o = baseline settings of the panel):
%   mode   = 'none'     ADC as read                                                                 [default]
%            'trial'    one constant per trial: median of its floor (figure 17)
%            'segments' one constant per stretch between the times of breaks
%   breaks = {'part of a code', [t1 t2 ...]; ...}: times [s after the end of the LED] where the floor steps; they are
%            moved to the time axis of the analysis (t = 0 at T(i).t_start) here, and those before it are ignored
%   manual = {'part of a code', counts; ...}: baseline set by hand, replaces the automatic one in those trials
% drift(i).base = baseline of every floor window [counts] (figures 17 and 18).
    o = with_defaults(o, struct('mode', 'none', 'breaks', {{}}, 'manual', {{}}), 'adc_baseline');
    if ~any(strcmp(o.mode, {'trial', 'segments', 'none'})), error('baseline mode must be ''trial'', ''segments'' or ''none''.'); end
    for i = 1:numel(T)
        T(i).counts = T(i).adc;  T(i).counts_frame = T(i).adc_frame;
        if isempty(T(i).adc), continue; end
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
        c = T(i).adc - at(T(i).ts - T(i).offset);  c(c < 0) = 0;  T(i).counts = c;
        if ~isempty(T(i).adc_frame)
            c = T(i).adc_frame - at(T(i).t);  c(c < 0) = 0;  T(i).counts_frame = c;
        end
        if ~strcmp(o.mode, 'none') || ~isempty(o.manual)
            fprintf('%s: baseline %s ADC counts subtracted\n', T(i).code, mat2str(level, 3));
        end
    end
end
