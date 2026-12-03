function L = read_control_log(file)
% READ_CONTROL_LOG  Log of a sensor-only control run (teleplot_*.csv or R_*.csv, no video) with ALL its LED pulses.
% Same time rules as read_sensor_log (seconds, t = 0 at the first valid row, rows with an absurd time dropped, SYNC rows
% out of the signal) but it keeps every pulse and the clipping counters, which read_sensor_log does not return.
%   L.t       time [s] from the first valid row
%   L.adc     ADC [counts] (average of the N oversampled conversions of the row)
%   L.clip0   fraction of the N conversions of the row clipped at 0 counts (CLIP0 / N)
%   L.pulses  [n x 2] start and end of every LED pulse [s]
%   L.sync    times of the SYNC marks [s]
%   L.dt      median sample period [s]
    T = readtable(file, 'VariableNamingRule', 'preserve');
    T.Properties.VariableNames = lower(T.Properties.VariableNames);
    t = column(T, {'timestamp(ms)'});
    adc = column(T, {'adc_raw', 'adc'});
    n = column(T, {'n'});
    clip0 = column(T, {'clip0'});
    led = column(T, {'led'});
    mark = marked(T, 'sync');

    dts = diff(t(isfinite(t)));
    if median(dts(dts > 0)) > 5, t = t / 1000; end                     % milliseconds -> s
    t(abs(t - movmedian(t, 25, 'omitnan')) > 5) = NaN;                 % rows with an absurd time
    t = t - t(find(isfinite(t), 1));                                   % t0 = first valid row (same as read_sensor_log)

    on = find(led == 1 & isfinite(t));
    L.pulses = zeros(0, 2);
    if ~isempty(on)
        first = [true; diff(on) > 1];  last = [diff(on) > 1; true];
        L.pulses = [t(on(first)), t(on(last))];
    end
    L.sync = t(mark & isfinite(t));

    row = isfinite(t) & isfinite(adc) & ~mark;
    [tu, iu] = unique(t(row));
    sel = find(row);  sel = sel(iu);
    L.t = tu;  L.adc = adc(sel);  L.clip0 = clip0(sel) ./ n(sel);
    L.dt = median(diff(tu));  L.file = file;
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

function m = marked(T, name)
    % true where the column NAME has a value (SYNC marks)
    m = false(height(T), 1);
    if ~ismember(name, T.Properties.VariableNames), return; end
    x = T.(name);
    if isnumeric(x) || islogical(x)
        m = ~isnan(double(x));
    else
        x = string(x);  m = ~ismissing(x) & strlength(strtrim(x)) > 0;
    end
end
