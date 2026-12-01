function R = r_feedback_table()
% R_FEEDBACK_TABLE  R_FEEDBACK of calibracion.csv (the one used for G) vs the one the firmware used, for every sensor
% log in datos/presion/crudos.
    root = project_root();
    f = dir(fullfile(root, 'datos', 'presion', 'crudos', 'R_*.csv'));
    code = regexprep({f.name}', '^R_|\.csv$', '');
    R_list = nan(numel(f), 1);  R_firmware = R_list;
    for i = 1:numel(f)
        R_list(i) = r_feedback_list(root, code{i});
        [~, ~, ~, ~, R_firmware(i)] = read_sensor_log(fullfile(f(i).folder, f(i).name), code{i}, root);
    end
    G_ratio = R_firmware ./ R_list;                    % G with the list / G logged by the firmware
    match = abs(R_list ./ R_firmware - 1) < 0.02;
    R = sortrows(table(string(code), R_list, round(R_firmware), G_ratio, match, ...
        'VariableNames', {'codigo', 'R_lista_ohm', 'R_firmware_ohm', 'G_lista_sobre_G_firmware', 'coincide'}), 'codigo');
end
