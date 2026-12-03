function control_diagnosis(S, R, PS, SC, L, o)
% CONTROL_DIAGNOSIS  Prints the diagnosis of a control run to the console, every statement with its numbers:
%   1  empty start vs empty end        2  empty vs asleep / paused vs running vs handling
%   3  floor at the LED pulses         4  steps of the floor found without looking at the pulses
%   5  slow drift of the floor (before / after the largest clean step, if there is one)
% S, R = control_stages, stage_floor;  PS = pulse_steps;  SC = floor_scan;  L = read_control_log.
% Settings: min_step = 0.005 counts (a difference smaller than this is not called a change), z_min = 3
    o = with_defaults(o, struct('min_step', 0.005, 'z_min', 3), 'control_diagnosis');
    ok = ~[R.omit];
    fprintf('\n================ DIAGNOSIS ================\n');

    % The largest clean step of the scan inside stretch 1 (no contact on either side): the empty start is judged on both sides
    cut = NaN;
    for j = 1:numel(SC.peaks)
        if ~SC.peaks(j).contaminated && SC.peaks(j).t > S(1).t0 && SC.peaks(j).t < S(1).t1, cut = SC.peaks(j).t; break; end
    end

    % 1. empty start vs empty end
    if isfinite(cut)
        segs = {sprintf('start before the step at %.0f s', cut), S(1).t0, cut - 60; sprintf('start after the step at %.0f s', cut), cut + 60, S(1).t1};
    else
        segs = {'start', S(1).t0, S(1).t1};
    end
    for q = 1:size(segs, 1)
        [sd, nb, lv] = block_medians(L.t, L.adc, segs{q, 2}, segs{q, 3}, 10, 20, 0.5);
        d = R(13).med - lv;  z = d / sqrt((sd / sqrt(nb))^2 + R(13).se^2);
        fprintf('1. Empty %s: floor %.4f counts; empty end %.4f (d = %+.4f, z = %+.1f): %s\n', segs{q, 1}, lv, R(13).med, d, z, verdict(d, z, o));
    end

    if isfinite(cut)
        ok(1) = false;
        fprintf('   (stretch 1 is left out of the group comparison: it contains the step at %.0f s)\n', cut);
    end

    % 2. groups
    groups = {'empty', 'static', 'running', 'handling'};
    fprintf('2. Floor by group (median of the stretch medians [min max], counts; omit stretches left out):\n');
    lvl = nan(1, numel(groups));
    for g = 1:numel(groups)
        idx = find(ok & strcmp({R.group}, groups{g}));
        if isempty(idx), continue; end
        v = [R(idx).med];  lvl(g) = median(v);
        fprintf('     %-9s stretches %-22s %.4f [%.4f %.4f]   contact %.1f %%\n', groups{g}, mat2str(idx), lvl(g), min(v), max(v), 100 * mean([R(idx).contact]));
    end
    pairs = {'running', 'static'; 'static', 'empty'; 'running', 'empty'};
    for p = 1:size(pairs, 1)
        ia = find(ok & strcmp({R.group}, pairs{p, 1}));  ib = find(ok & strcmp({R.group}, pairs{p, 2}));
        if isempty(ia) || isempty(ib), continue; end
        % differences between stretches of the same pair of groups (every combination) against the noise of the levels
        dd = [];
        for a = ia, for b = ib, dd(end + 1) = R(a).med - R(b).med; end, end %#ok<AGROW>
        se = median([R(ia).se, R(ib).se]);
        fprintf('     %s - %s: median of the stretch differences %+.4f counts (range %+.4f .. %+.4f; level noise of a stretch ~ %.4f)\n', ...
            pairs{p, 1}, pairs{p, 2}, median(dd), min(dd), max(dd), se);
    end

    % 3. LED pulses
    valid = isfinite([PS.d]);  clean = valid & ~[PS.contaminated];
    st = find([PS.step]);
    fprintf('3. LED pulses: %d with a floor window on both sides, %d clean (< contact on both sides), %d with a step (|d| >= %.3f and |z| >= %g).\n', ...
        nnz(valid), nnz(clean), numel(st), o.min_step, o.z_min);
    if any(clean)
        fprintf('     clean pulses: median d %+.4f, largest |d| %.4f counts (pulse %d)\n', median([PS(clean).d]), ...
            max(abs([PS(clean).d])), find(clean & abs([PS.d]) == max(abs([PS(clean).d])), 1));
    end
    for k = st, fprintf('     step at pulse %d (t = %.0f s): %.4f -> %.4f counts, z = %+.1f\n', k, PS(k).t, PS(k).pre, PS(k).post, PS(k).z); end
    cont = find(valid & [PS.contaminated]);
    if ~isempty(cont)
        fprintf('     contaminated by contact (judged with the 10 percentile instead): ');
        for k = cont, fprintf('%d (d_p10 %+.4f)  ', k, PS(k).d_p10); end
        fprintf('\n');
    end
    dl = [PS.d_led];  fprintf('     inside the pulse (button pressed) the floor differs from the one before by %+.4f counts at most (|d_led| max over clean pulses)\n', ...
        max(abs(dl(clean)), [], 'omitnan'));

    % 4. steps of the floor, without looking at the pulses
    fprintf('4. Largest steps of the floor (scan of %g s windows, independent of the pulses):\n', 60);
    if isempty(SC.peaks), fprintf('     none above the threshold\n'); end
    for j = 1:numel(SC.peaks)
        P = SC.peaks(j);
        if P.near, where = sprintf('AT pulse %d (%.0f s away)', P.pulse, P.dist); else, where = sprintf('%.0f s from the nearest pulse (%d): NOT the button', P.dist, P.pulse); end
        if P.contaminated, extra = '  [contact on one side: not a floor step]'; else, extra = ''; end
        fprintf('     t = %6.0f s  d = %+.4f counts  %s%s\n', P.t, P.d, where, extra);
    end

    % 5. slow drift: 60 s blocks of the floor without contact (< 2 % of contact samples), linear fit [counts/hour]
    [bt, bm] = clean_blocks(L, 60, 0.5, 0.02);
    if isfinite(cut)
        report_slope('stretch 1 before the step', bt, bm, bt >= S(1).t0 & bt < cut - 60);
        report_slope('from the step to the end of the run', bt, bm, bt >= cut + 60);
    else
        report_slope('whole run', bt, bm, true(size(bt)));
    end
    fprintf('===========================================\n');
end

function v = verdict(d, z, o)
    if abs(d) >= o.min_step && abs(z) >= o.z_min, v = 'CHANGED'; else, v = 'no change'; end
end

function [bt, bm] = clean_blocks(L, block_s, contact, max_contact)
    % Centres and floor (median of the samples < contact) of the blocks with at most max_contact of contact samples
    ed = 0:block_s:L.t(end);  bt = [];  bm = [];
    for i = 1:numel(ed) - 1
        x = L.adc(L.t >= ed(i) & L.t < ed(i + 1));
        if numel(x) < 0.5 * block_s / L.dt || mean(x >= contact) > max_contact, continue; end
        bt(end + 1) = ed(i) + block_s / 2;  bm(end + 1) = median(x(x < contact)); %#ok<AGROW>
    end
end

function report_slope(label, bt, bm, m)
    if nnz(m) < 5, fprintf('5. Drift %s: too few clean blocks\n', label); return; end
    c = polyfit(bt(m) / 3600, bm(m), 1);
    fprintf('5. Drift %s: %+.4f counts/hour (%d blocks, %.0f..%.0f s, floor %.4f -> %.4f)\n', label, c(1), nnz(m), min(bt(m)), max(bt(m)), bm(find(m, 1)), bm(find(m, 1, 'last')));
end
