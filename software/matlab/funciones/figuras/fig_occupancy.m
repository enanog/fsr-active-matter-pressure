function fig_occupancy(T, ~, s, style)
% FIG_OCCUPANCY  (4) Occupancy of the arena: robots/cm², time average, one panel per trial, same colour scale (up to
% the 99th percentile of every cell). Needs the per-robot positions (the panel reads them with add_positions).
% Settings: cell_mm = 2.5 [mm];  arena_d_mm = 185 [mm] (inner diameter)
    s = with_defaults(s, struct('cell_mm', 2.5, 'arena_d_mm', 185), 'fig_occupancy');
    figure('Name', 'Occupancy', 'Position', [2 2 17 11]);
    tiledlayout('flow', 'TileSpacing', 'compact');
    values = [];
    for i = find(~arrayfun(@(e) isempty(e.x), T))
        nexttile;
        values = [values; draw_occupancy(T(i).x, T(i).y, T(i).nf, s.cell_mm, s.arena_d_mm)]; %#ok<AGROW>
        title(style.labels{i}, 'Color', style.colors(i, :), 'FontSize', 9, 'Interpreter', 'none');
    end
    set(findobj(gcf, 'Type', 'axes'), 'CLim', [0 prctile(values, 99)]);
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = 'robots/cm^2';
    style.save('occupancy');
end
