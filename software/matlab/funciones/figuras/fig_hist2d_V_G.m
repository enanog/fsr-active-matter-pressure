function fig_hist2d_V_G(T, A, s, style)
% FIG_HIST2D_V_G  (8) 2D histogram of V vs G of the frames with contact (G above the floor of the trial), one panel
% per trial; colour = fraction of all the frames of the trial (log, same scale in every panel). Title: % of the frames
% without contact (under the floor: they are not in the panel).
% Settings: cells = [25 20]   number of cells [G V]
    s = with_defaults(s, struct('cells', [25 20]), 'fig_hist2d_V_G');
    idx = find(A.has_G);
    if A.G_max <= min(A.G_floor(idx)), warning('fig_hist2d_V_G: no G above the floor, figure skipped'); return; end
    eG = logspace(log10(min(A.G_floor(idx))), log10(A.G_max), s.cells(1) + 1);
    eV = linspace(0, max(vertcat(T.V)), s.cells(2) + 1);
    figure('Name', '2D histogram V vs G', 'Position', [2 2 17 11]);
    tl = tiledlayout('flow', 'TileSpacing', 'compact');
    top = 0;
    for i = idx
        valid = isfinite(T(i).G_frame) & isfinite(T(i).V);
        contact = valid & T(i).G_frame >= A.G_floor(i);
        C = histcounts2(T(i).G_frame(contact), T(i).V(contact), eG, eV) / nnz(valid);
        top = max(top, max(C(:)));
        nexttile;
        histogram2('XBinEdges', eG, 'YBinEdges', eV, 'BinCounts', C, 'DisplayStyle', 'tile', 'ShowEmptyBins', 'off', ...
                   'EdgeColor', 'none');
        set(gca, 'XScale', 'log', 'ColorScale', 'log', 'XTick', 10.^(-15:5), 'Layer', 'top');   % a label every decade
        title({style.labels{i}, sprintf('no contact (G < %.2g µS): %.0f %%', A.G_floor(i), 100 * (1 - nnz(contact) / nnz(valid)))}, ...
              'Color', style.colors(i, :), 'FontSize', 9, 'Interpreter', 'none');
    end
    set(findobj(gcf, 'Type', 'axes'), 'CLim', [top / 1000 top]);   % three decades of colour
    cb = colorbar;  cb.Layout.Tile = 'east';  cb.Label.String = 'fraction of the frames';
    xlabel(tl, 'G [\muS]');  ylabel(tl, 'V [mm/s]');
    style.save('hist2d_V_G');
end
