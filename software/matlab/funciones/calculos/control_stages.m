function S = control_stages(pulses, o)
% CONTROL_STAGES  The 13 stretches between the 14 LED pulses of the control protocol. Stretch k goes from the end of
% pulse k to the start of pulse k+1 and has the state written at pulse k of the protocol:
%   1 start (empty)   2 adding sleeping robots   3 robots added (asleep)   4 switched on (robots fall)   5 running
%   6 paused          7 running (robots taken out and put back)   8 running   9 paused   10 running   11 paused
%   12 removing robots   13 empty
% Only the part inside the margins is analysed: o.margin_after_s after the end of a pulse (button, hand on the
% breadboard) and o.margin_before_s before the next one. o.early_s(k) = extra seconds cut at the end of stretch k:
% before pulse 10 the robots were switched on ~10 s early, so stretch 9 loses its last 15 s.
% o.omit = numbers of the stretches left out of every comparison (the hand is on the sensor, robots fall, ...): they are
% still drawn (yellow, hollow) but stage_floor results, group comparisons and control_trials skip them.
% Settings: margin_after_s = 15, margin_before_s = 3, early_s (1 x 13, default zeros with 15 in stretch 9),
%           omit = [4 7], names, short, kinds (13 cells each)
% S(k): k, name, short, kind ('empty' | 'adding' | 'asleep' | 'running' | 'paused' | 'removing' | 'omit'; 'omit' when k is in
%       o.omit), kind0 (the kind of the protocol), 
%       group ('empty' | 'static' | 'running' | 'handling' | 'omit'), omit, t_a / t_b (pulse end / next pulse start),
%       t0 / t1 (analysed part) [s]
    early = zeros(1, 13);  early(9) = 15;
    o = with_defaults(o, struct('margin_after_s', 15, 'margin_before_s', 3, 'early_s', early, 'omit', [4 7], ...
        'names', {{'Start (empty)', 'Adding sleeping robots', 'Robots added (asleep)', 'Robots switched on (some fall)', ...
                   'Running', 'Paused', 'Running (robots taken out and put back)', 'Running', 'Paused', ...
                   'Running (switched on ~10 s before the LED)', 'Paused', 'Removing robots', 'Empty'}}, ...
        'short', {{'1 empty', '2 adding', '3 asleep', '4 on', '5 run', '6 pause', '7 run*', '8 run', '9 pause', ...
                   '10 run', '11 pause', '12 removing', '13 empty'}}, ...
        'kinds', {{'empty', 'adding', 'asleep', 'running', 'running', 'paused', 'running', 'running', 'paused', ...
                   'running', 'paused', 'removing', 'empty'}}), 'control_stages');
    if size(pulses, 1) ~= 14
        error('control_stages: %d LED pulses found, the protocol has 14.', size(pulses, 1));
    end
    S = struct('k', num2cell(1:13));
    for k = 1:13
        S(k).name = o.names{k};  S(k).short = o.short{k};  S(k).kind0 = o.kinds{k};  S(k).kind = o.kinds{k};
        if ismember(k, o.omit), S(k).kind = 'omit'; end
        switch S(k).kind
            case 'empty',                        S(k).group = 'empty';
            case {'adding', 'asleep', 'paused'}, S(k).group = 'static';
            case 'running',                      S(k).group = 'running';
            case 'removing',                     S(k).group = 'handling';
            otherwise,                           S(k).group = 'omit';
        end
        S(k).omit = ismember(k, o.omit);
        S(k).t_a = pulses(k, 2);  S(k).t_b = pulses(k + 1, 1);
        S(k).t0 = S(k).t_a + o.margin_after_s;
        S(k).t1 = S(k).t_b - o.margin_before_s - o.early_s(k);
    end
end
