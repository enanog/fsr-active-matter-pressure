function SC = floor_scan(L, pulses, o)
% FLOOR_SCAN  Step detector for the no-contact floor that does not look at the pulses: the floor (median of the samples <
% contact_counts) in bins of o.bin_s; at every bin edge, d = median of the o.win_s after - median of the o.win_s before.
% The largest |d| are the steps of the floor, and then it is checked how far each one is from the nearest LED pulse.
% Settings: bin_s = 5, win_s = 60, min_n = 20 (samples for a bin), contact_counts = 0.5, min_step = 0.008 counts,
%           n_peaks = 6, near_s = 20 (a step this close to a pulse counts as 'at the pulse'), max_contact = 0.1
% SC.t, SC.d       bin edge and difference after - before [counts]; SC.contact = largest contact fraction of the two sides
% SC.peaks(j)      t, d, contact, contaminated (contact > max_contact), dist (to the nearest pulse start or end [s]),
%                  pulse (number of that pulse), near (dist <= near_s)
    o = with_defaults(o, struct('bin_s', 5, 'win_s', 60, 'min_n', 20, 'contact_counts', 0.5, 'min_step', 0.008, ...
        'n_peaks', 6, 'near_s', 20, 'max_contact', 0.1), 'floor_scan');
    ed = 0:o.bin_s:L.t(end);  nb = numel(ed) - 1;
    b = discretize(L.t, ed);
    med = nan(nb, 1);  ct = nan(nb, 1);
    for i = 1:nb
        x = L.adc(b == i);
        if numel(x) < o.min_n, continue; end
        ct(i) = mean(x >= o.contact_counts);
        x = x(x < o.contact_counts);
        if numel(x) >= o.min_n / 2, med(i) = median(x); end
    end
    h = round(o.win_s / o.bin_s);
    d = nan(nb, 1);  cw = nan(nb, 1);
    for i = h + 1:nb - h + 1
        pre = med(i - h:i - 1);  post = med(i:i + h - 1);
        if nnz(isfinite(pre)) < h / 2 || nnz(isfinite(post)) < h / 2, continue; end
        d(i) = median(post, 'omitnan') - median(pre, 'omitnan');
        cw(i) = max(mean(ct(i - h:i - 1), 'omitnan'), mean(ct(i:i + h - 1), 'omitnan'));
    end
    SC.t = ed(1:nb)';  SC.d = d;  SC.contact = cw;
    % Greedy peaks: largest |d| first, at least 2 windows apart from the ones already taken
    [~, order] = sort(abs(d), 'descend');
    taken = [];  SC.peaks = struct('t', {}, 'd', {}, 'contact', {}, 'contaminated', {}, 'dist', {}, 'pulse', {}, 'near', {});
    allp = [pulses(:, 1); pulses(:, 2)];
    for i = order'
        if ~isfinite(d(i)), continue; end                      % NaN sorts first in a descending sort
        if abs(d(i)) < o.min_step || numel(taken) >= o.n_peaks, break; end
        if any(abs(SC.t(i) - taken) < 2 * o.win_s), continue; end
        taken(end + 1) = SC.t(i); %#ok<AGROW>
        [dist, j] = min(abs(SC.t(i) - allp));
        j = mod(j - 1, size(pulses, 1)) + 1;
        SC.peaks(end + 1) = struct('t', SC.t(i), 'd', d(i), 'contact', cw(i), 'contaminated', cw(i) > o.max_contact, ...
                                   'dist', dist, 'pulse', j, 'near', dist <= o.near_s);
    end
end
