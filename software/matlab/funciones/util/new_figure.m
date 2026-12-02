function f = new_figure(name, size_cm)
% NEW_FIGURE  New figure called NAME. Docked figures (general.docked = true) all go to the same group of tabs and
% ignore SIZE_CM; floating ones open with SIZE_CM = [width height] [cm] (default [17 9]).
    if nargin < 2 || isempty(size_cm), size_cm = [17 9]; end
    f = figure('Name', name);
    if ~strcmp(f.WindowStyle, 'docked')                % setting Position on a docked figure would undock it
        f.Units = 'centimeters';  f.Position = [2 2 size_cm];
    end
end
