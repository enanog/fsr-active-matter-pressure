function lab = time_axis_label(T)
% TIME_AXIS_LABEL  x label of the time axes [min]: from the activation when t_start > 0, from the LED otherwise.
    u = unique([T.t_start]);
    if any(u > 0)
        lab = sprintf('t after activation (%s s after the LED) [min]', strjoin(arrayfun(@(v) sprintf('%g', v), u, 'UniformOutput', false), ', '));
    else
        lab = 't after the LED [min]';
    end
end
