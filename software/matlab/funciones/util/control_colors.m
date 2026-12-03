function rgb = control_colors(kind)
% CONTROL_COLORS  Colour of a stage kind: empty = grey, adding / asleep / paused = blue, removing = green,
% running = red, omit = light yellow.
    switch kind
        case 'empty',                     rgb = [0.45 0.45 0.45];
        case {'adding', 'asleep', 'paused'}, rgb = [0.00 0.45 0.74];
        case 'removing',                  rgb = [0.20 0.60 0.30];
        case 'running',                   rgb = [0.85 0.33 0.10];
        case 'omit',                      rgb = [0.93 0.80 0.25];
        otherwise,                        rgb = [0 0 0];
    end
end
