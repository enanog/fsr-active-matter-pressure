function legend_by_mode(ax, language, grouped, location)
% LEGEND_BY_MODE  Legend of a plot with trials. Grouped by mode: a header entry (no symbol) before the trials of each
% mode, in drawing order; entries that are not a trial (e.g. the normal curve) go last. Trials are recognised by the
% Tag of each curve (= trial code), the DisplayName is the legend text. Without mixed modes it is a plain legend.
%   language = 'en' (headers COUNTERCLOCKWISE / CLOCKWISE / RANDOM) | 'es' (default)
%   grouped  = false: plain legend, only the entries (default true)
%   location = 'inside' (default, MATLAB's choice) | 'south' (outside, below; in a tiled layout below all the tiles,
%              several columns) | 'east' (outside, to the right)
    if nargin < 1, ax = gca; end
    if nargin < 2, language = 'es'; end
    if nargin < 3, grouped = true; end
    if nargin < 4, location = 'inside'; end
    delete(findobj(ax, 'Tag', 'cabecera_modo'));
    h = flipud(ax.Children);                                           % Children = newest first
    h = h(arrayfun(@(o) isprop(o, 'DisplayName') && strlength(o.DisplayName) > 0, h));
    [key, name] = arrayfun(@(o) trial_mode([char(o.Tag) ' ' char(o.DisplayName)]), h, 'UniformOutput', false);
    is_trial = ~cellfun(@isempty, key);
    if ~grouped || numel(unique(key(is_trial))) < 2
        place_legend(legend(ax, h), ax, location);
        return
    end
    hold(ax, 'on');
    items = gobjects(0, 1);  previous = '';
    for k = find(is_trial)'
        if ~strcmp(key{k}, previous)
            if strcmp(language, 'en')
                name{k} = regexprep(name{k}, {'^Antihorario$', '^Horario$', '^Aleatorio$', '^Sin modo$'}, ...
                                    {'Counterclockwise', 'Clockwise', 'Random', 'No mode'});
            end
            if strcmp(key{k}, 'otro'), txt = upper(name{k}); else, txt = sprintf('%s (%s)', upper(name{k}), key{k}); end
            items(end + 1, 1) = plot(ax, NaN, NaN, 'LineStyle', 'none', 'Marker', 'none', ...
                                     'Tag', 'cabecera_modo', 'DisplayName', txt); %#ok<AGROW>
            previous = key{k};
        end
        items(end + 1, 1) = h(k); %#ok<AGROW>
    end
    place_legend(legend(ax, [items; h(~is_trial)]), ax, location);
end

function place_legend(lg, ax, location)
    % Moves a legend out of the axes: below ('south', up to 4 columns) or to the right ('east'). In a tiled layout it
    % goes below / right of all the tiles, so one legend serves every panel.
    if isempty(lg) || strcmp(location, 'inside'), return; end
    tiled = isa(ax.Parent, 'matlab.graphics.layout.TiledChartLayout');
    switch location
        case 'south'
            if tiled, lg.Layout.Tile = 'south'; else, lg.Location = 'southoutside'; end
            lg.NumColumns = min(numel(lg.String), 4);
        case 'east'
            if tiled, lg.Layout.Tile = 'east'; else, lg.Location = 'eastoutside'; end
    end
end
