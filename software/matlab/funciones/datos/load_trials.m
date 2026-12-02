function E = load_trials(filters, duration_s, read_robots, t_start_s)
% LOAD_TRIALS  Reads the trials whose code contains any of the texts in FILTERS ({} = choose from a list), only
% DURATION_S seconds from T_START_S seconds after the end of the last LED pulse (Inf = everything). T_START_S (default
% 0) = robot activation, the same for every trial: it becomes t = 0 of the video and of the sensor, and everything before
% it is dropped. The video already starts at the end of the LED, so the frames with t_video in [T_START_S, T_START_S +
% DURATION_S] are kept and shifted by -T_START_S; the sensor keeps t_sensor in [offset, offset + DURATION_S] with
% offset = end of the LED + T_START_S. READ_ROBOTS (default true): false = VP_<code>_robots.csv is not read when
% VP_<code>_conjunto.csv exists (much faster; x, y, omega stay empty).
% Trials come sorted by mode (AH, HO, AL, other) and by date inside each mode. One element of E per trial (field
% names in Spanish, as before):
%   codigo, modo ('AH' | 'HO' | 'AL' | 'otro'), modo_nombre, etiqueta ('30/10 11:00 · AH'), raiz (repository)
%   t_inicio    T_START_S [s after the end of the LED] (t = 0 of t and of ts - desfase)
%   t, V        video time of every frame [real s after t_inicio] and mean speed of the robots in that frame [mm/s]
%   nf          number of frames;  N = robots in every frame;  v2, w2 = mean of v^2 [mm^2/s^2] and w^2 [rad^2/s^2]
%   conjunto    table with one row per frame from VP_<code>_conjunto.csv (n_pared = robots in the wall layer, ...)
%   omega       w of every observed robot in every frame [°/s] (> 0 counterclockwise; no interpolated values)
%   x, y        position of every robot in every frame [mm], origin at the centre of the arena
%   fila_rob    frame (row of t) of every position of x, y (0 if that frame is not in t)
%   ts, adc, G  sensor: time grid [s of the sensor], ADC [counts] interpolated on it and G = adc * K [uS], NaN
%               outside the analysed spans ([] without log)
%   adc_cuadro, G_cuadro   ADC [counts] and G [uS] at the sensor sample nearest to every video frame
%   G_cuadro    G at the instant of every frame [uS] (t_sensor = desfase + t_video)
%   paso, desfase, K   grid step [s], video-sensor offset [s] (end of the LED + t_inicio), factor [uS/count]
%   R_lista, R_firmware   R_FEEDBACK [ohm] of calibracion.csv (the only one used for G) and the firmware's
% Video time base: the time-lapse records exactly 2.997 frames per real second (30000/1001/10); VidFetch exported t, v
% and omega with the value set in its window (3.0 for these files, read from VP_..._info.json), so t is multiplied and
% v, omega divided by 3.0/2.997. The sensor log is processed like FSRScope: uniform grid, G = ADC * K with K from the R
% of calibracion.csv, crop / exclusions / sync offset from datos/presion/config/<code>.json.
    if nargin < 2, duration_s = Inf; end
    if nargin < 3, read_robots = true; end
    if nargin < 4 || isempty(t_start_s), t_start_s = 0; end
    if ~isnumeric(t_start_s) || ~isscalar(t_start_s) || ~isfinite(t_start_s) || t_start_s < 0
        error('t_start_s must be a finite number >= 0 [s after the end of the LED].');
    end
    root = project_root();
    folder = fullfile(root, 'datos', 'video', 'trayectorias');
    f = [dir(fullfile(folder, 'VP_*_robots.csv'))
         dir(fullfile(folder, 'VP_*_conjunto.csv'))];
    all_codes = unique(regexprep({f.name}, '^VP_(.+?)(\(\d+\))?_(robots|conjunto)\.csv$', '$1'));
    if isempty(filters)
        [sel, ok] = listdlg('ListString', all_codes, 'SelectionMode', 'multiple', ...
                            'PromptString', 'Ensayos:', 'ListSize', [300 300]);
        if ~ok, error('No se eligió ningún ensayo.'); end
        codes = all_codes(sel);
    else
        codes = all_codes(contains(all_codes, filters));
    end
    if isempty(codes), error('Ningún ensayo coincide. Disponibles:\n  %s', strjoin(all_codes, '\n  ')); end
    codes = sort(codes);                               % by mode (AH, HO, AL, unknown), by date inside (stable sort)
    [~, o] = sort(cellfun(@(c) find([strcmp(trial_mode(c), {'AH', 'HO', 'AL'}), true], 1), codes));
    codes = codes(o);
    for i = 1:numel(codes)
        fprintf('Leyendo %s\n', codes{i});
        E(i) = read_trial(root, codes{i}, duration_s, read_robots, t_start_s); %#ok<AGROW>
    end
    labels = trial_labels(codes);
    [E.etiqueta] = labels{:};
end

%% ---------------------------------------------- one trial ----------------------------------------------
function e = read_trial(root, code, duration_s, read_robots, t_start_s)
    % --- trajectories (one file, or parts (1), (2)... of a split video joined with the gap of cortes.json)
    folder = fullfile(root, 'datos', 'video', 'trayectorias');
    parts = dir(fullfile(folder, ['VP_' code '*_robots.csv']));
    robots = fullfile(folder, {parts.name});
    ensembles = regexprep(robots, '_robots\.csv$', '_conjunto.csv');
    if isempty(parts)                                  % only the _conjunto.csv: no positions nor omega
        pc = dir(fullfile(folder, ['VP_' code '*_conjunto.csv']));
        ensembles = fullfile(folder, {pc.name});
        read_robots = false;
        fprintf('  sin VP_%s_robots.csv: solo medias del conjunto (sin posiciones ni ω por robot)\n', code);
    end
    has_ensemble = ~isempty(ensembles) && all(cellfun(@isfile, ensembles));
    if has_ensemble && ~isempty(parts)                 % a _conjunto.csv older than its _robots.csv is stale
        old = cellfun(@(f) getfield(dir(f), 'datenum'), ensembles) < [parts.datenum]; %#ok<GFLD>
        if any(old)
            warning('%s: el _conjunto.csv es más viejo que el _robots.csv; se recalculan las medias desde los robots. Regeneralo con software/herramientas/exportar_conjunto.py %s', ...
                    code, code);
            has_ensemble = false;
        end
    end

    % Group averages per frame: VP_<code>_conjunto.csv when it exists (one row per frame, already averaged)
    C = table();
    if has_ensemble
        for k = 1:numel(ensembles)
            C = append_part(C, read_ensemble(ensembles{k}), root, code, k);
        end
        C = cut_video(C, t_start_s, duration_s);
    end

    % Robots (one row per robot and frame): positions and omega of every robot, or the means without _conjunto.csv
    R = table();
    if read_robots || ~has_ensemble
        for k = 1:numel(robots)
            R = append_part(R, read_trajectory(robots{k}), root, code, k);
        end
        R = cut_video(R, t_start_s, duration_s);
    end
    if ~has_ensemble
        fprintf('  sin VP_%s_conjunto.csv: medias calculadas desde los robots (generalo con software/herramientas/exportar_conjunto.py)\n', code);
        R.v2 = R.speed_mm_s .^ 2;  R.w2 = deg2rad(R.omega) .^ 2;     % for the kinetic energy (omega in rad/s)
        S = groupsummary(R, 'frame', 'mean', {'t_s', 'speed_mm_s', 'v2', 'w2'});   % one row per frame, NaN left out
        C = table(S.frame, S.mean_t_s, S.GroupCount, S.mean_speed_mm_s, S.mean_v2, S.mean_w2, 'VariableNames', ...
                  {'frame', 't_s', 'N', 'V_media_mm_s', 'v2_media_mm2_s2', 'w2_media_rad2_s2'});
    end
    if isempty(R)
        x = [];  y = [];  omega = [];  pos_frame = [];
    else
        observed = ismember(R.status, ["detectado", "detectado (umbral relajado)", "manual"]);
        x = R.x_mm;  y = R.y_mm;  omega = R.omega(observed & isfinite(R.omega));
        [~, pos_frame] = ismember(R.frame, C.frame);   % frame (row of C) of every position
    end

    % --- sensor
    if isempty(C), error('%s: no video frames after t_start = %g s (after the end of the LED).', code, t_start_s); end
    [ts, adc, G, step, offset, K, R_list, R_firmware] = read_sensor(root, code, duration_s, t_start_s);
    if isempty(ts)
        fprintf('  video %.1f min desde t = %g s después del fin del LED (sin registro del sensor)\n', max(C.t_s) / 60, t_start_s);
    else
        fprintf('  video %.1f min y sensor %.1f min desde t = %g s después del fin del LED (t_sensor = %.2f s)\n', ...
                max(C.t_s) / 60, (ts(end) - offset) / 60, t_start_s, offset);
    end
    G_frame = nan(height(C), 1);  adc_frame = nan(height(C), 1);
    if ~isempty(G)
        idx = round((offset + C.t_s - ts(1)) / step) + 1;   % nearest grid sample to every frame
        ok = idx >= 1 & idx <= numel(G);
        G_frame(ok) = G(idx(ok));  adc_frame(ok) = adc(idx(ok));
    end

    [mode, mode_name] = trial_mode(code);
    e = struct('codigo', code, 'modo', mode, 'modo_nombre', mode_name, ...
               'raiz', root, 't_inicio', t_start_s, 't', C.t_s, 'V', C.V_media_mm_s, 'nf', height(C), ...
               'v2', C.v2_media_mm2_s2, 'w2', C.w2_media_rad2_s2, 'N', C.N, 'conjunto', {C}, ...
               'omega', omega, 'x', x, 'y', y, 'fila_rob', pos_frame, ...
               'ts', ts, 'adc', adc, 'adc_cuadro', adc_frame, 'G', G, 'G_cuadro', G_frame, 'paso', step, 'desfase', offset, 'K', K, ...
               'R_lista', R_list, 'R_firmware', R_firmware);
end

%% ---------------------------------------------- video ----------------------------------------------
function T = cut_video(T, t_start_s, duration_s)
    % Keeps t_video [s after the end of the LED] in [t_start_s, t_start_s + duration_s] and moves t = 0 to t_start_s
    T = T(T.t_s >= t_start_s & T.t_s <= t_start_s + duration_s, :);
    T.t_s = T.t_s - t_start_s;
end

function T = read_trajectory(file)
    % VP_..._robots.csv: one row per robot and frame, in the real time base
    o = detectImportOptions(file);
    o.SelectedVariableNames = intersect({'frame', 't_s', 'x_mm', 'y_mm', 'speed_mm_s', 'omega_deg_s', ...
                                         'omega_rad_s', 'status'}, o.VariableNames);
    o = setvartype(o, 'status', 'string');
    T = readtable(file, o);
    if ismember('omega_deg_s', T.Properties.VariableNames)
        T.omega = T.omega_deg_s;
    else
        T.omega = rad2deg(T.omega_rad_s);
    end
    T = T(:, {'frame', 't_s', 'x_mm', 'y_mm', 'speed_mm_s', 'omega', 'status'});
    f = fps_exported(file) / fps_real();               % real time base: t * f, v / f, omega / f
    if abs(f - 1) > 1e-6
        T.t_s = T.t_s * f;  T.speed_mm_s = T.speed_mm_s / f;  T.omega = T.omega / f;
        [~, name] = fileparts(file);
        fprintf('  %s: base de tiempo %g -> %.4f cuadros/s reales (t x%.5f, v y ω /%.5f)\n', ...
                name, f * fps_real(), fps_real(), f, f);
    end
end

function C = read_ensemble(file)
    % VP_..._conjunto.csv: one row per frame. Real time base like read_trajectory: t * f; columns ending in _mm_s,
    % _deg_s, _rad_s / f; _mm2_s2, _rad2_s2, _uJ_kg / f^2
    C = readtable(file, detectImportOptions(file));
    f = fps_exported(file) / fps_real();
    if abs(f - 1) > 1e-6
        v = C.Properties.VariableNames;
        C.t_s = C.t_s * f;
        for c = v(endsWith(v, {'_mm_s', '_deg_s', '_rad_s'})), C.(c{1}) = C.(c{1}) / f; end
        for c = v(endsWith(v, {'_mm2_s2', '_rad2_s2', '_uJ_kg'})), C.(c{1}) = C.(c{1}) / f ^ 2; end
        [~, name] = fileparts(file);
        fprintf('  %s: base de tiempo %g -> %.4f cuadros/s reales (t x%.5f, v y ω /%.5f)\n', ...
                name, f * fps_real(), fps_real(), f, f);
    end
end

function T = append_part(T, Tk, root, code, k)
    % Appends part k of a split video: t and frame continue after part k-1 plus the unrecorded gap (cortes.json)
    if k > 1
        gap = cut_gap(root, code, k - 1);
        Tk.t_s = Tk.t_s + max(T.t_s) + gap;
        Tk.frame = Tk.frame + max(T.frame) + 1 + round(gap * fps_real());
    end
    T = [T; Tk];
end

function fr = fps_real()
    % Frames per real second of the camera time-lapse (29.97 fps played, x10)
    fr = 30000 / 1001 / 10;
end

function fr = fps_exported(file)
    % Frames per real second VidFetch used when it exported FILE (VP_..._info.json, 'cuadros_por_segundo_real')
    fr = 3.0;
    info = regexprep(file, '\.csv$', '_info.json');
    if isfile(info)
        J = jsondecode(fileread(info));
        if isfield(J, 'cuadros_por_segundo_real'), fr = J.cuadros_por_segundo_real; return; end
    end
    warning('%s: sin cuadros_por_segundo_real en el _info.json; se supone 3.0 cuadros/s.', file);
end

function gap = cut_gap(root, code, k)
    % Unrecorded seconds between part k and k+1 (datos/video/cortes.json, written by FSRScope / medir_corte.py)
    J = jsondecode(fileread(fullfile(root, 'datos', 'video', 'cortes.json')));
    gap = J.(matlab.lang.makeValidName(code)).hueco_s(k);
end

%% ---------------------------------------------- sensor ----------------------------------------------
function [tu, A, G, step, offset, K, R_list, R_firmware] = read_sensor(root, code, duration_s, t_start_s)
    % ADC [counts] and G = ADC * K [uS] on a uniform grid, only from offset = end of the LED + T_START_S to
    % offset + DURATION_S [s]; NaN inside that span
    % where FSRScope excludes data (t_start / t_end / exclusions of the JSON stay in s of the sensor)
    tu = [];  A = [];  G = [];  step = NaN;  offset = NaN;  K = NaN;  R_list = NaN;  R_firmware = NaN;
    f = fullfile(root, 'datos', 'presion', 'crudos', ['R_' code '.csv']);
    if ~isfile(f), return; end
    [t, adc, is_full, led_end, R_firmware] = read_sensor_log(f, code, root);
    [cal, an, J] = sensor_config(root, code);

    % --- K only from the R_FEEDBACK of calibracion.csv (nothing is computed from the log)
    R_list = r_feedback_list(root, code);
    if isnan(R_list)
        error('%s no tiene R_FEEDBACK en datos/presion/calibracion.csv: agregá la fila "%s,<ohm>,<nota>".', code, code);
    end
    K = cal.v_ref * 1e6 / (cal.adc_fs * cal.v_exc * R_list);

    offset = led_end;                                  % t_sensor = offset + t_video
    if isfield(J, 'sync') && isfield(J.sync, 'offset_auto') && ~J.sync.offset_auto, offset = J.sync.offset_s; end
    if isnan(offset), offset = 0; end
    offset = offset + t_start_s;                       % t = 0 at the robot activation

    % --- uniform grid (same samples as FSRScope: it starts at t(1)), kept only from the activation on
    step = an.step_s;
    tu = (t(1):step:t(end))';
    A = interp1(t, adc, tu);                           % ADC [counts]: everything starts from here
    inside = tu >= offset & tu <= offset + duration_s;
    tu = tu(inside);  A = A(inside);
    % --- analysis mask (crop, excluded spans, saturation if FSRScope says so)
    m = true(size(tu));
    if ~isempty(an.t_start), m = m & tu >= an.t_start; end
    if ~isempty(an.t_end), m = m & tu <= an.t_end; end
    ex = reshape(an.exclusions, [], 2);
    for j = 1:size(ex, 1)
        m = m & ~(tu >= min(ex(j, :)) & tu <= max(ex(j, :)));
    end
    if an.exclude_saturated
        m = m & ~(interp1(t, double(adc >= cal.adc_fs - 0.5 | is_full), tu, 'next', 1) > 0);
    end
    A(~m) = NaN;
    G = A * K;                                         % uS, only after the ADC is cropped and masked
end
