function T = add_positions(T, E_pos)
% ADD_POSITIONS  Copies the per-robot positions (x, y, pos_frame) of E_pos = load_trials(codes, duration_s, true) into
% the trials of T that do not have them (DATA run with read_positions = false). Trials are matched by code.
    for i = 1:numel(T)
        if ~isempty(T(i).x), continue; end
        k = find(strcmp({E_pos.codigo}, T(i).code), 1);
        if ~isempty(k), T(i).x = E_pos(k).x;  T(i).y = E_pos(k).y;  T(i).pos_frame = E_pos(k).fila_rob; end
    end
end
