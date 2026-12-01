function [t, adc, is_full, led_end, R_firmware] = read_sensor_log(file, code, root)
% READ_SENSOR_LOG  Valid rows of a sensor log R_<code>.csv:
%   t          time [s] from the first valid row (the same origin as the LED)
%   adc        ADC value [counts] (average of the oversampled conversions of the row)
%   is_full    true where every oversampled conversion of the row was clipped at full scale
%   led_end    end of the LAST LED pulse [s] (video t = 0); NaN without pulse
%   R_firmware R_FEEDBACK the firmware used to log G (from its G/ADC factor), only to compare with calibracion.csv
    T = readtable(file, 'VariableNamingRule', 'preserve');             % keeps 'timestamp(ms)' (no warning)
    T.Properties.VariableNames = lower(T.Properties.VariableNames);
    t = column(T, {'timestamp(ms)'});
    adc = column(T, {'adc_raw', 'adc'});
    G_fw = column(T, {'g', 'g_us'});
    R_fw = column(T, {'r', 'r_ohm'});
    led = column(T, {'led'});
    is_full = column(T, {'clipsat'}) >= column(T, {'n'}) & column(T, {'n'}) > 0;
    mark = false(height(T), 1);
    if ismember('sync', T.Properties.VariableNames), mark = ~ismissing(T.sync); end

    dts = diff(t(isfinite(t)));
    if median(dts(dts > 0)) > 5, t = t / 1000; end                      % milliseconds -> s
    t(abs(t - movmedian(t, 25, 'omitnan')) > 5) = NaN;                 % rows with an absurd time
    t = t - t(find(isfinite(t), 1));                                   % t0 = first valid row (same as the LED)
    on = find(led == 1);  led_end = NaN;
    if numel(on) >= 3
        pulses = 1 + nnz(diff(on) > 1);
        if pulses > 1
            warning('%s: %d pulsos de LED; se usa el fin del último (%.2f s).', code, pulses, t(on(end)));
        end
        led_end = t(on(end));
    end
    row = isfinite(t) & isfinite(adc) & ~mark;
    [t, iu] = unique(t(row));
    sel = find(row);  sel = sel(iu);
    adc = adc(sel);  G_fw = G_fw(sel);  R_fw = R_fw(sel);  is_full = is_full(sel);

    K_fw = NaN;                                                        % firmware factor [uS/count]
    ok = adc > 0.05 & G_fw > 0;
    if nnz(ok) > 10
        K_fw = median(G_fw(ok) ./ adc(ok));
    else
        ok = adc > 0.05 & R_fw > 0;
        if nnz(ok) > 10, K_fw = median(1e6 ./ (R_fw(ok) .* adc(ok))); end
    end
    cal = sensor_config(root, code);
    R_firmware = cal.v_ref * 1e6 / (cal.adc_fs * cal.v_exc * K_fw);
end

function x = column(T, names)
    % First existing column of NAMES as double (NaN if none)
    x = nan(height(T), 1);
    for k = 1:numel(names)
        if ismember(names{k}, T.Properties.VariableNames)
            x = T.(names{k});
            if ~isnumeric(x), x = str2double(string(x)); end
            x = double(x);
            return
        end
    end
end
