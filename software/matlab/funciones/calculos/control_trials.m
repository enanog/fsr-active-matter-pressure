function T = control_trials(L, S, K, o)
% CONTROL_TRIALS  The stretches of a control run as "trials", so that the pressure figures (fig_G_survival,
% fig_skewness_dG, fig_dG_histogram, ...) run on them unchanged. Every stretch is resampled on a uniform grid of
% o.step_s (linear interpolation, as the sensor grid of load_trials) and converted to G [uS] = counts x K.
%   o.by = 'segment' (default): one trial per stretch (the omitted ones only if o.omit = true)
%        = 'group': one trial per group of stretches (empty / static / running / handling): the stretches of the group
%          one after the other, separated by o.gap_s of NaN so that no ΔG pairs two stretches (gap >= longest ΔT)
%   o.cuts = [stretch time; ...] [s]: splits that stretch at that time, leaving o.cut_margin_s on each side
%            (the floor step of stretch 1 at ~785 s: the two halves have different floors)
%   o.adding_is_handling = true: the stretch where the robots are put on the sensor by hand ('adding') goes to the group
%            'handling' with the removal, not to 'static': the hand touches the sensor (contacts up to ~100 uS) and
%            would be the whole difference of that group
% Settings: by = 'segment', omit = false, cuts = zeros(0, 2), cut_margin_s = 30, step_s = 0.05, gap_s = 150,
%           groups = {'empty', 'static', 'running', 'handling'}, adding_is_handling = true
% T(i): code, label (= name of the stretch or group), kind (colour), group, step [s], dur [s], n_seg, adc [counts], counts
%       (= adc), K, G [uS], ts [s]. Same names as make_trials where the figures read them.
    o = with_defaults(o, struct('by', 'segment', 'omit', false, 'cuts', zeros(0, 2), 'cut_margin_s', 30, 'step_s', 0.05, ...
        'gap_s', 150, 'groups', {{'empty', 'static', 'running', 'handling'}}, 'adding_is_handling', true), 'control_trials');
    seg = struct('name', {}, 'kind', {}, 'group', {}, 't0', {}, 't1', {});
    for k = 1:numel(S)
        if S(k).omit && ~o.omit, continue; end
        c = [];  if ~isempty(o.cuts), c = sort(o.cuts(o.cuts(:, 1) == k, 2)); end
        edges = [S(k).t0; c(:); S(k).t1];
        for q = 1:numel(edges) - 1
            a = edges(q) + (q > 1) * o.cut_margin_s;  b = edges(q + 1) - (q < numel(edges) - 1) * o.cut_margin_s;
            name = S(k).short;
            if numel(edges) > 2, name = regexprep(name, '^(\d+)', ['$1' char('a' + q - 1)]); end
            grp = S(k).group;  if o.adding_is_handling && strcmp(S(k).kind, 'adding'), grp = 'handling'; end
            seg(end + 1) = struct('name', name, 'kind', S(k).kind, 'group', grp, 't0', a, 't1', b); %#ok<AGROW>
        end
    end
    T = struct('code', {}, 'label', {}, 'kind', {}, 'group', {}, 'step', {}, 'dur', {}, 'n_seg', {}, 'adc', {}, 'counts', {}, ...
               'K', {}, 'G', {}, 'ts', {});
    switch o.by
        case 'segment'
            for q = 1:numel(seg)
                T(end + 1) = one_trial(seg(q).name, seg(q).kind, seg(q).group, resample(L, seg(q), o.step_s), 1, o.step_s, K); %#ok<AGROW>
            end
        case 'group'
            gap = nan(round(o.gap_s / o.step_s), 1);
            for g = 1:numel(o.groups)
                idx = find(strcmp({seg.group}, o.groups{g}));
                if isempty(idx), continue; end
                x = [];
                for q = idx, x = [x; resample(L, seg(q), o.step_s); gap]; end %#ok<AGROW>
                x = x(1:end - numel(gap));                          % no gap after the last stretch
                kind = o.groups{g};  if strcmp(kind, 'static'), kind = 'asleep'; elseif strcmp(kind, 'handling'), kind = 'removing'; end
                T(end + 1) = one_trial(o.groups{g}, kind, o.groups{g}, x, numel(idx), o.step_s, K); %#ok<AGROW>
            end
        otherwise
            error('control_trials: by must be ''segment'' or ''group''.');
    end
end

function x = resample(L, seg, step)
    tu = (seg.t0:step:seg.t1)';
    x = interp1(L.t, L.adc, tu, 'linear', NaN);
end

function e = one_trial(name, kind, group, x, n_seg, step, K)
    e = struct('code', name, 'label', name, 'kind', kind, 'group', group, 'step', step, 'dur', numel(x) * step, 'n_seg', n_seg, ...
               'adc', x, 'counts', x, 'K', K, 'G', x * K, 'ts', (0:numel(x) - 1)' * step);
end
