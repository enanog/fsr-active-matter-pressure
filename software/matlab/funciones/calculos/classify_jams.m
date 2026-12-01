function state = classify_jams(T, jam)
% CLASSIFY_JAMS  Jam (1) / free (2) / not used (0) of every frame and sensor sample of every trial, each with its own
% threshold jam.u(i) (jam_threshold): a frame is 'jam' when Vs < u, 'free' when Vs > u; stretches shorter than
% jam.min_dur_s -> 0. Every sensor sample takes the state of its nearest frame (at most one frame away).
% state.frames{i} (one per frame), state.samples{i} (one per sensor sample), state.stretch{i} (id of the stretch of
% every sensor sample, so ΔG never joins two stretches).
    n = numel(T);
    state = struct('frames', {cell(1, n)}, 'samples', {cell(1, n)}, 'stretch', {cell(1, n)});
    for i = 1:n
        Ci = classify_states(struct('V', T(i).V, 't', T(i).t, 'ts', T(i).ts, 'desfase', T(i).offset), ...
                             jam.u(i), 2, jam.smooth_s, jam.min_dur_s);   % Ci(1) = threshold jam.u(i)
        state.frames{i} = Ci(1).est{1};  state.samples{i} = Ci(1).est_s{1};  state.stretch{i} = Ci(1).tramo_s{1};
        fprintf('%s | threshold %.3f mm/s (min Vs %.3f): jam %.1f %% (%.1f s), free %.1f %% of the time\n', T(i).code, ...
                jam.u(i), jam.Vs_min(i), 100 * mean(state.frames{i} == 1), nnz(state.frames{i} == 1) * median(diff(T(i).t)), ...
                100 * mean(state.frames{i} == 2));
    end
end
