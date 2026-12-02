function style = make_style(T, general, saving)
% MAKE_STYLE  What the figures need to look alike and to be saved:
%   style.codes, style.labels     trial codes (files, console) and names (legends, titles)
%   style.colors, lines, markers  one colour per trial in the family of its mode (trial_styles)
%   style.legend(ax)              legend of a plot with trials (general.legend_mode)
%   style.save(name)              last call of every figure: lets MATLAB draw it (drawnow) and saves it as
%                                 <folder>/<name>__<codes>.<format> when saving.on is true
% general: line_per_mode, legend_mode ('full' = grouped by mode | 'short' | 'none'), legend_location ('south' |
%          'east' | 'inside')
% saving:  on, folder ('' = informes/figuras/matlab_figuras, relative to the project, absolute, or 'ask' = dialog),
%          formats ({'.png', ...}), resolution [dpi]
    general = with_defaults(general, struct('duration_min', 60, 't_start_s', 0, 'docked', true, 'read_positions', false, 'line_per_mode', false, ...
        'legend_mode', 'short', 'legend_location', 'south', 'label_date', false), 'make_style (general)');
    saving = with_defaults(saving, struct('on', false, 'folder', '', 'formats', {{'.png'}}, 'resolution', 300), ...
                           'make_style (saving)');
    style.codes = {T.code};  style.labels = {T.label};
    [style.colors, style.lines, style.markers] = trial_styles({T.mode}, general.line_per_mode);
    loc = general.legend_location;
    switch general.legend_mode
        case 'full',  style.legend = @(ax) legend_by_mode(ax, 'en', true, loc);    % grouped by mode
        case 'short', style.legend = @(ax) legend_by_mode(ax, 'en', false, loc);   % plain list of the trial names
        case 'none',  style.legend = @(ax) legend(ax, 'off');
        otherwise,    error('legend_mode must be ''full'', ''short'' or ''none''.');
    end
    style.save = make_saver(T, saving);
end

function save = make_saver(T, saving)
    % Output folder: default, relative to the project root, absolute, or chosen in a dialog
    % drawnow at the end of each figure: R2025a+ warns "Could not find node in node tree" (and may leave plots
    % unfinished) when many figures are built in a row without letting the renderer catch up
    save = @(name) finish_figure(name, '', '', saving);
    if ~saving.on, return; end
    folder = strtrim(char(saving.folder));
    if isempty(folder)
        out_dir = fullfile(T(1).root, 'informes', 'figuras', 'matlab_figuras');
    elseif strcmpi(folder, 'ask')
        out_dir = uigetdir(fullfile(T(1).root, 'informes', 'figuras'), 'Folder for the figures');
        if isequal(out_dir, 0), fprintf('No folder chosen: figures will not be saved.\n'); return; end
    elseif ~isempty(regexp(folder, '^([A-Za-z]:[\\/]|[\\/])', 'once'))   % C:\..., \\server\..., /...
        out_dir = folder;
    else
        out_dir = fullfile(T(1).root, folder);
    end
    if ~isfolder(out_dir), mkdir(out_dir); end
    fprintf('Figures are saved in %s\n', out_dir);
    codes = {T.code};
    suffix = ['__' strjoin(codes, '-')];
    if numel(suffix) > 112, suffix = sprintf('__%dtrials_%s_to_%s', numel(T), codes{1}, codes{end}); end
    save = @(name) finish_figure(name, out_dir, suffix, saving);
end

function finish_figure(name, out_dir, suffix, saving)
    drawnow;
    if ~isempty(out_dir), export_figure(gcf, fullfile(out_dir, [name suffix]), saving.formats, saving.resolution); end
end
