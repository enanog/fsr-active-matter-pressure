function [n_wall, wall_label] = wall_robots(T, o)
% WALL_ROBOTS  Robots at the wall in every frame of every trial (figures 13 and 14).
% Settings (o = wall settings of the panel):
%   criterion  = 'touching' robots touching the wall: centre within margin_mm of the contact radius at its angle
%                           (needs the per-robot positions; without them the 'layer' criterion is used)
%                'layer'    first ring: n_pared of VP_<code>_conjunto.csv (centre within half a diameter of the
%                           contact radius)
%   margin_mm  = 1.5 [mm]. Contact radius = most frequent r of the first-ring robots in each 15° sector (it changes
%                ~4 mm around the arena: perspective, arena not perfectly round), smoothed with the neighbours
%   robot_d_mm = 33 [mm] robot body diameter (first ring = r ≥ r_contact - D/2)
    o = with_defaults(o, struct('criterion', 'touching', 'margin_mm', 1.5, 'robot_d_mm', 33), 'wall_robots');
    n = numel(T);  n_wall = cell(1, n);
    if strcmp(o.criterion, 'layer'), wall_label = 'robots in the wall layer'; else, wall_label = 'robots touching the wall'; end
    for i = 1:n
        use_layer = strcmp(o.criterion, 'layer');
        if ~use_layer && (isempty(T(i).x) || isempty(T(i).pos_frame))
            warning('%s: no per-robot positions (read_positions = false): robots at the wall from the layer criterion.', T(i).code);
            use_layer = true;
        end
        if use_layer
            n_wall{i} = T(i).n_layer;
            continue
        end
        r = hypot(T(i).x, T(i).y);                     % distance of every robot centre to the arena centre [mm]
        sector = min(floor(mod(atan2d(T(i).y, T(i).x), 360) / 15) + 1, 24);   % 15° sectors
        ok = isfinite(r) & T(i).pos_frame > 0;
        r_layer = prctile(r(ok), 99.5) - o.robot_d_mm / 2;   % first ring (same threshold as n_pared)
        r_peak = nan(24, 1);                           % contact radius of each sector: most frequent r of the first ring
        for b = 1:24
            rb = r(ok & sector == b & r >= r_layer);
            if numel(rb) < 100, continue; end
            [hc, ed] = histcounts(rb, r_layer:0.25:max(rb) + 0.25);
            [~, jm] = max(hc);  r_peak(b) = (ed(jm) + ed(jm + 1)) / 2;
        end
        r_peak = movmean([r_peak(end); r_peak; r_peak(1)], 3, 'omitnan');  r_peak = r_peak(2:end - 1);   % with neighbours
        touch = ok & r >= r_peak(sector) - o.margin_mm;
        n_wall{i} = accumarray(T(i).pos_frame(ok), double(touch(ok)), [T(i).nf 1]);   % robots touching, per frame
        fprintf('%s: contact radius %.1f to %.1f mm around the arena; %.1f robots touching the wall per frame (%.1f in the layer)\n', ...
                T(i).code, min(r_peak), max(r_peak), mean(n_wall{i}), nnz(ok & r >= r_layer) / T(i).nf);
    end
end
