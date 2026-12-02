function T = make_trials(E_raw, label_date)
% MAKE_TRIALS  Trials with English field names from the output of load_trials:
%   code, label, mode, mode_name, root, t_start, t, V, nf, v2, w2, N, x, y, ts, step, offset, K, R_list
%   t_start     robot activation [s after the end of the LED] = t = 0 of t and of ts - offset
%   label       legend / title name: 'AL · 22 robots' (label_date = false) or '30/10 11:00 · AL' (true)
%   pos_frame   frame (row of t) of every position of x, y (0 if that frame is not in t)
%   n_layer     robots in the wall layer in every frame (n_pared of VP_<code>_conjunto.csv; NaN if missing)
%   adc         ADC [counts] on the grid ts, as read (crop and mask applied; the floor is computed from it)
%   adc_frame   ADC [counts] at the sensor sample nearest to every frame of t
%   G_measured, G_frame_measured   G as read [uS] (apply_baseline subtracts the baseline from them)
%   G, G_frame  G used by the figures (set by apply_contact_floor)
    mode_names = struct('AH', 'Counterclockwise', 'HO', 'Clockwise', 'AL', 'Random', 'otro', 'No mode');
    T = struct('code', {E_raw.codigo}, 'label', {E_raw.etiqueta}, 'mode', {E_raw.modo}, ...
               'mode_name', cellfun(@(m) mode_names.(m), {E_raw.modo}, 'UniformOutput', false), 'root', {E_raw.raiz}, ...
               't_start', {E_raw.t_inicio}, ...
               't', {E_raw.t}, 'V', {E_raw.V}, 'nf', {E_raw.nf}, 'v2', {E_raw.v2}, 'w2', {E_raw.w2}, 'N', {E_raw.N}, ...
               'x', {E_raw.x}, 'y', {E_raw.y}, 'pos_frame', {E_raw.fila_rob}, 'ts', {E_raw.ts}, 'adc', {E_raw.adc}, 'adc_frame', {E_raw.adc_cuadro}, ...
               'G_measured', {E_raw.G}, 'G_frame_measured', {E_raw.G_cuadro}, 'G', {E_raw.G}, 'G_frame', {E_raw.G_cuadro}, ...
               'step', {E_raw.paso}, 'offset', {E_raw.desfase}, 'K', {E_raw.K}, 'R_list', {E_raw.R_lista}, 'n_layer', []);
    for i = 1:numel(T)
        if ~label_date                                 % names without date and time: mode and number of robots
            tok = regexp(T(i).code, '_(\d+)[A-Za-z]+_\d+$', 'tokens', 'once');
            if isempty(tok), T(i).label = T(i).mode; else, T(i).label = sprintf('%s · %s robots', T(i).mode, tok{1}); end
        end
        T(i).n_layer = nan(T(i).nf, 1);
        if ismember('n_pared', E_raw(i).conjunto.Properties.VariableNames), T(i).n_layer = E_raw(i).conjunto.n_pared; end
    end
    fprintf('Order: %s\n', strjoin(strcat({T.mode}, {': '}, {T.code}), ' | '));
end
