function save_control_figure(name, out_dir, saving)
% SAVE_CONTROL_FIGURE  Last call of every control figure: drawnow (the renderer must finish before exporting) and, when
% saving.on is true, saves the current figure as <out_dir>/<name>.<format> for every format of saving.formats.
    drawnow;
    if saving.on && ~isempty(out_dir)
        export_figure(gcf, fullfile(out_dir, name), saving.formats, saving.resolution);
    end
end
