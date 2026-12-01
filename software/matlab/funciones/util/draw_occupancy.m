function values = draw_occupancy(x, y, n_frames, cell_mm, arena_d_mm)
% DRAW_OCCUPANCY  Map of robots/cm² in the current axes: robots counted in every cell / number of frames / cell area
% (a time average), only inside the arena (circle drawn). Returns the values of the cells inside the arena, for a
% common colour scale between panels.
    R = arena_d_mm / 2;
    b = -R:cell_mm:R;                                  % cell edges [mm]
    c = (b(1:end - 1) + b(2:end)) / 2 / 10;            % cell centres [cm]
    inside = hypot(c, c') <= R / 10;
    occ = histcounts2(x, y, b, b)' / n_frames / (cell_mm / 10) ^ 2;   % rows = y
    imagesc(c, c, occ, 'AlphaData', inside);  axis xy equal tight off
    rectangle('Position', R / 10 * [-1 -1 2 2], 'Curvature', 1, 'EdgeColor', [0.3 0.3 0.3]);
    values = occ(inside);
end
