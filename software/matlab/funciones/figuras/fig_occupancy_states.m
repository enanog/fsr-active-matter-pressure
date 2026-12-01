function fig_occupancy_states(T, A, s, style)
% FIG_OCCUPANCY_STATES  (15) Occupancy of the arena (robots/cm², average over the frames of each state): one row per
% trial, columns total / free / jam, same colour scale in every panel (up to the 99th percentile of every cell). Title
% = % of the time in that state. Needs A.state and the per-robot positions.
% Settings: cell_mm = 5 [mm] (larger than figure 4: the jam maps have few frames);  arena_d_mm = 185 [mm]
    s = with_defaults(s, struct('cell_mm', 5, 'arena_d_mm', 185), 'fig_occupancy_states');
    if ~isfield(A, 'state'), error('Run the section "Jam / free classification" before this figure.'); end
    idx = find(~arrayfun(@(e) isempty(e.x), T));  names = {'total', 'free', 'jam'};
    figure('Name', 'Occupancy: total, free, jam', 'Position', [2 2 17 min(4 * numel(idx) + 2, 28)]);
    tiledlayout(numel(idx), 3, 'TileSpacing', 'tight');
    values = [];
    for i = idx
        st = A.state.frames{i};  in_state = {true(size(st)), st == 2, st == 1};
        for q = 1:3
            nexttile;
            use = T(i).pos_frame > 0;  use(use) = in_state{q}(T(i).pos_frame(use));
            values = [values; draw_occupancy(T(i).x(use), T(i).y(use), nnz(in_state{q}), s.cell_mm, s.arena_d_mm)]; %#ok<AGROW>
            title(sprintf('%s · %s %.0f %%', style.labels{i}, names{q}, 100 * mean(in_state{q})), ...
                  'Color', style.colors(i, :), 'FontSize', 8, 'FontWeight', 'normal', 'Interpreter', 'none');
        end
    end
    set(findobj(gcf, 'Type', 'axes'), 'CLim', [0 prctile(values, 99)]);
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = 'robots/cm^2';
    style.save('occupancy_total_free_jam');
end
