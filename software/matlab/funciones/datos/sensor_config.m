function [cal, an, J] = sensor_config(root, code)
% SENSOR_CONFIG  Settings of a sensor log from datos/presion/config/<code>.json (written by FSRScope), with defaults
% for whatever the file does not set.
%   cal = v_ref [V], v_exc [V], adc_fs [counts]
%   an  = step_s [s], t_start, t_end, exclusions (n x 2) [s of the sensor], exclude_saturated
%   J   = the whole JSON (struct() if there is no file); J.sync.offset_auto / offset_s = sync offset set by hand
    J = struct();
    file = fullfile(root, 'datos', 'presion', 'config', [code '.json']);
    if isfile(file), J = jsondecode(fileread(file)); end
    cal = fill(J, 'calibration', struct('v_ref', 3.3, 'v_exc', 0.7534, 'adc_fs', 1023));
    an = fill(J, 'analysis', struct('step_s', 0.05, 't_start', [], 't_end', [], 'exclusions', [], 'exclude_saturated', false));
end

function s = fill(J, field, s)
    % Defaults S overwritten by the fields present in J.(field)
    if ~isfield(J, field), return; end
    for f = fieldnames(s)'
        if isfield(J.(field), f{1}), s.(f{1}) = J.(field).(f{1}); end
    end
end
