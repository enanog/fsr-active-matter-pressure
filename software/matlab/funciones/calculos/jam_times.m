function times = jam_times(T, jam, o)
% JAM_TIMES  Durations of jams, slow episodes and free stretches (adapted from Colantuono et al. figs. 1c-d: there Δt
% is the time between two exits; here the state comes from Vs and the threshold jam.u(i) of each trial). Durations
% come from the frame times (a video gap cuts the stretch).
% Settings (o):
%   tau_th        = 0      [s] a jam shorter than this is not a jam (the paper's threshold between bursting and
%                          clogging); Vs is smoothed over smooth_s, so shorter jams are not resolved anyway
%   free_min_s    = 0      [s] free stretches shorter than this between two jams are joined to the jam (0 = off)
%   include_edges = false  false = stretches cut by the start / end of the record or by a video gap are left out
% times.Tc{i} = complete jams ≥ tau_th; Tall{i} = every complete slow episode, also the ones < tau_th; Tb{i} =
% complete free stretches between two jams; Tb_cut{i} = free stretches cut by the start, the end or a gap; Ti{i} =
% time between the starts of two consecutive jams; times.tau_th.
    o = with_defaults(o, struct('tau_th', 0, 'free_min_s', 0, 'include_edges', false), 'jam_times');
    n = numel(T);
    Tc = cell(1, n);  Tb = cell(1, n);  Ti = cell(1, n);  Tall = cell(1, n);  Tb_cut = cell(1, n);
    for i = 1:n
        t = T(i).t(:);  dtc = median(diff(t));  vs = jam.Vs{i}(:);
        st = 1 * (vs < jam.u(i)) + 2 * (vs >= jam.u(i));  st(~isfinite(vs)) = 0;   % 1 jam, 2 free, 0 not usable
        gap = [false; diff(t) > 2 * dtc];              % true = first frame after a video gap
        for pass = 1:2                                 % 1: short free between two jams -> jam; 2: short jam -> free
            new = [true; diff(st) ~= 0 | gap(2:end)];
            first = find(new);  last = [first(2:end) - 1; numel(st)];
            dur = t(last) - t(first) + dtc;  s = st(first);
            before = [0; s(1:end - 1)];  after = [s(2:end); 0];
            joined_prev = ~gap(first);  joined_next = [~gap(last(1:end - 1) + 1); false];   % neighbour not across a gap
            if pass == 1
                change = s == 2 & dur < o.free_min_s & before == 1 & after == 1 & joined_prev & joined_next;  new_state = 1;
            else                                       % state after pass 1: every complete slow episode, short ones too
                Tall{i} = dur(s == 1 & (o.include_edges | (joined_prev & before ~= 0 & joined_next & after ~= 0)));
                change = s == 1 & dur < o.tau_th;  new_state = 2;
            end
            for k = find(change)', st(first(k):last(k)) = new_state; end
        end
        new = [true; diff(st) ~= 0 | gap(2:end)];
        first = find(new);  last = [first(2:end) - 1; numel(st)];
        dur = t(last) - t(first) + dtc;  s = st(first);
        before = [0; s(1:end - 1)];  after = [s(2:end); 0];
        % Censored stretch: starts at the record start, after a gap or after unusable frames, or ends likewise
        start_seen = ~gap(first) & before ~= 0;
        end_seen = [~gap(last(1:end - 1) + 1); false] & after ~= 0;
        use = o.include_edges | (start_seen & end_seen);
        Tc{i} = dur(s == 1 & use);  Tb{i} = dur(s == 2 & use);  Tb_cut{i} = dur(s == 2 & ~(start_seen & end_seen));
        kj = find(s == 1);                             % time between the starts of two consecutive jams
        Ti{i} = [];
        for a = 1:numel(kj) - 1
            if ~o.include_edges && ~(start_seen(kj(a)) && start_seen(kj(a + 1))), continue; end
            if any(gap(first(kj(a)) + 1:first(kj(a + 1)))), continue; end
            Ti{i}(end + 1, 1) = t(first(kj(a + 1))) - t(first(kj(a)));
        end
        fprintf('%s: %d slow episodes (%d ≥ %g s; %.1f %% of the time in jam; mean T_c %.1f s, max. %.1f s), %d free stretches (mean T_b %.1f s), %d intervals between jams\n', ...
                T(i).code, numel(Tall{i}), numel(Tc{i}), o.tau_th, 100 * mean(st == 1), mean(Tc{i}), max([Tc{i}; NaN]), ...
                numel(Tb{i}), mean(Tb{i}), numel(Ti{i}));
    end
    times = struct('Tc', {Tc}, 'Tb', {Tb}, 'Ti', {Ti}, 'Tall', {Tall}, 'Tb_cut', {Tb_cut}, 'tau_th', o.tau_th);
end
