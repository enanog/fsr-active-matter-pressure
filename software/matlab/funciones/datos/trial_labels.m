function labels = trial_labels(codes)
% TRIAL_LABELS  Readable names from codes AAAAMMDD_HHMM_NNMODE_TT: 'dd/mm HH:MM · MODE'. The year is added only if the
% trials span several years and the number of robots only if it is not the same in all of them.
    tok = regexp(codes, '^(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})_(\d+)', 'tokens', 'once');
    ok = find(~cellfun(@isempty, tok));
    with_year = numel(unique(cellfun(@(t) t{1}, tok(ok), 'UniformOutput', false))) > 1;
    with_robots = numel(unique(cellfun(@(t) t{6}, tok(ok), 'UniformOutput', false))) > 1;
    labels = codes;                                    % codes that do not follow the pattern stay as they are
    for k = ok(:)'
        t = tok{k};
        txt = [t{3} '/' t{2}];
        if with_year, txt = [txt '/' t{1}]; end %#ok<AGROW>
        txt = [txt ' ' t{4} ':' t{5}]; %#ok<AGROW>
        key = trial_mode(codes{k});
        if ~strcmp(key, 'otro'), txt = [txt ' · ' key]; end %#ok<AGROW>
        if with_robots, txt = sprintf('%s · %s robots', txt, t{6}); end
        labels{k} = txt;
    end
end
