%% jamming_figures_adc.m  -  the same panel as jamming_figures.m, but every calculation works on the ADC counts
% (what the firmware sends correctly) and only the results go to G [uS] = counts x K, with K from the R_FEEDBACK of
% datos/presion/calibracion.csv. Order in DATA: ADC as read -> floor -> baseline -> contact floor -> skewness of
% ΔADC -> adc_to_G. The figures are the same functions as in jamming_figures.m and draw G in uS.
% Every calculation and every figure is a function in funciones/ (one per file):
%   funciones/datos     reading the trials (load_trials, make_trials, add_positions, read_sensor_log, ...)
%   funciones/calculos  floor, baseline, contact floor, skewness of ΔG, jam threshold, robots at the wall,
%                       jam / free classification, jam times
%   funciones/figuras   fig_*.m, one per figure: fig_xxx(T, A, s, style)
%   funciones/util      with_defaults, make_style, legend_by_mode, export_figure, plot helpers (plot_ccdf, ...)
% This file only sets the parameters and calls them. The settings of a figure go in a struct s at the start of its
% section: a field that is not set takes the default written at the top of the function (help fig_xxx lists them all;
% a misspelled field stops with an error that lists the valid ones). Shared settings are structs too (general, contact_opts,
% ...) and go to the functions of DATA.
% T = trials, A = results of DATA used by the figures, style = colours, legend and saving (make_style).
% Ctrl+Enter runs one section, F5 runs everything. A commented section = figure switched off (select it and Ctrl+T
% to switch it on). Every trial keeps its colour in every figure; the colour family gives the motion mode (from the
% code): AH counterclockwise = blues, HO clockwise = greens, AL random = reds / oranges.
% Figures:
%   1  Distribution of V                       7  ΔG histogram (ΔT of maximum skewness and ΔT set by hand)
%   2  1 - F(V)                                8  2D histogram of V vs G
%   3  Kinetic energy distribution             9  P(G ≥ g) in free flow and in jams
%   4  Occupancy of the arena                 10  Quantiles of G in jams vs free flow (Q-Q)
%   5  Survival function of G                 11  P(t ≥ τ): slow-episode durations (or time between jams)
%   6  Skewness of ΔG vs ΔT                   12  P(T_b ≥ τ): burst duration (free stretch between jams)
%   6b No-contact floor of G                  13  <E_rot>/<E_tr> and mean robots at the wall, per trial
%                                             14  G vs robots at the wall, frame by frame
%                                             15  Occupancy of the arena: total, free and jam
%                                             16  Mean speed vs time, V(t)
%                                             18  Drift of the floor of G, one panel per trial

clc; clear; close all;

%% ================================ TRIALS AND SHARED SETTINGS ================================
% After changing anything here: run this section and then DATA (or F5). Trials are only read again when the set,
% the duration, t_start or read_positions change.
here = fileparts(mfilename('fullpath'));
if isempty(here) || ~isfolder(fullfile(here, 'funciones')), here = fileparts(which('jamming_figures_adc')); end
addpath(genpath(fullfile(here, 'funciones')));

% ---- Trial sets: each entry is part of a trial code (date_time is enough) ----
trial_sets = struct();
trial_sets.counterclockwise_22    = {'20261030_1100', '20261030_1600', '20261106_1600'};
trial_sets.random_22              = {'20261030_1200', '20261030_1430', '20261112_1600', '20261116_1100'};
trial_sets.all_22                 = {'20261030_1100', '20261030_1200', '20261030_1430', '20261030_1600', '20261106_1600', ...
                                     '20261112_1600', '20261116_1100'};                     % every trial with 22 robots
trial_sets.all_since_oct30        = {'20261030_1100', '20261030_1200', '20261030_1430', '20261030_1600', '20261106_1600', ...
                                     '20261112_1600', '20261116_1100', '20261117_1300', '20261117_1600'};
trial_sets.random_removing_robots = {'20261116_1100', '20261117_1300', '20261117_1600'};    % random mode, 22 -> 20 / 21 robots

% ---- General (data and look of every figure) ----
general = struct();
general.t_start_s       = 60*5;          % robot activation [s after the end of the LED], the same for every trial: it is
                                      % t = 0 of every figure and everything before it is dropped (0 = from the LED)
general.duration_min    = 40;         % minutes after t_start (video and sensor cut to the same span); Inf = all
general.read_positions  = true;       % false = only VP_<code>_conjunto.csv (fast); the per-robot positions are read when
                                      % figure 4 needs them. true = read VP_<code>_robots.csv from the start
general.line_per_mode   = true;      % true: line style per mode (AH -, HO -., AL --) besides the colour family
general.legend_mode     = 'full';    % 'full' = grouped by mode (one header per mode); 'short' = plain list of the
                                      % trial names; 'none' = no legends. Numbers per trial always go to the console
general.legend_location = 'south';    % 'south' = outside, below the plots; 'east' = outside, to the right; 'inside'
general.docked          = true;       % true = every figure as a tab of the same docked group; false = floating windows
                                      % (saved images take the size of the window they are drawn in)
general.label_date      = true;      % true = names with date and time ('30/10 11:00 · AH'); false = mode and number of
                                      % robots ('AH · 22 robots'; trials with the same name are told apart by colour)

% ---- Comparisons (uncomment ONE line: it replaces trial_set and duration_min above) ----
% trial_set = 'all_22';                 general.duration_min = 60;   % 1. every trial with 22 robots (AH and AL), 60 min
% trial_set = 'random_22';              general.duration_min = 60;   % 2. random (AL), 22 robots, 60 min
% trial_set = 'counterclockwise_22';    general.duration_min = 60;   % 3. counterclockwise (AH), 22 robots, 60 min
% trial_set = 'random_removing_robots'; general.duration_min = 40;   % 4. random, 22 -> 21 -> 20 robots, 40 min
trial_set = 'all_since_oct30';        general.duration_min = 40;   % 5. the 9 trials since 30/10 (floor comparison)

% ---- Saving (every figure) ----
saving = struct();
saving.on         = false;            % true: every figure -> <folder>/<figure>__<codes>.<format>
saving.folder     = 'ask';            % '' = informes/figuras/matlab_figuras; relative path = from the project root;
                                      % absolute path = as is; 'ask' = choose the folder in a dialog (once per DATA run)
saving.formats    = {                 % one per line; % in front switches a format off
    '.png'
    % '.pdf'
    % '.svg'
    % '.fig'
};
saving.resolution = 300;              % dpi of the images (.png .jpg .tif)

% ---- Contact floor in ADC counts (figures 5-10, 14) ----
contact_opts = struct();
contact_opts.floor_counts = 0;        % contact floor [ADC counts above the baseline], the same for every trial
                                      % (never below 0.005 counts = resolution of the floor: 0 means 0.005)
contact_opts.below_floor  = 'exclude';  % 'zero' = counts under the floor set to 0; 'exclude' = left as read, out of log axes

% ---- ΔG = G(t) - G(t - ΔT) (figures 6 and 7) ----
dG_opts = struct();
dG_opts.search     = [0.05 1000];    % ΔT swept in figure 6 [s] (from - to); above the longest trial it is cut there
dG_opts.log        = false;            % true = n values evenly spaced in log ΔT and log x axis in figure 6
dG_opts.n          = 12000;             % (log = true) number of ΔT values
dG_opts.step       = 0.05;             % (log = false) step of the linear sweep [s]
dG_opts.max_search = 0.05;              % the ΔT of maximum skewness is searched only up to this [s]: at long ΔT one or two
                                      % events near the start or the end of a trial decide the skewness
dG_opts.manual     = 2.5;             % window set by hand [s]
dG_opts.stride     = 'grid';          % 'grid' = t advances one sensor step (overlapping, every t of the record);
                                      % 'dT' = t advances ΔT at a time (non-overlapping increments, ~N/L values per ΔT)
dG_opts.min_n      = 3;               % fewer increments than this -> no skewness (3 = as before; with 'dT' the curve ends at ΔT ~ D / min_n)

% ---- No-contact floor of G (baseline, figure 6b) ----
floor_opts = struct();
floor_opts.window_s     = 60;         % window of the floor [s] (60 = one value per minute)
floor_opts.cap_counts   = 5;          % floor = most frequent G under this many ADC counts in each window (the level the
                                      % signal goes back to between contacts; in counts, independent of K)
floor_opts.min_fraction = 0.1;        % less than this fraction of a window under the cap = sensor loaded the whole window
                                      % (a jam): that window has no floor

% ---- Baseline: floor subtracted from the ADC before everything else [counts] ----
% The floor changes between trials (0.005 to 1.3 counts) but stays almost constant along each one: it jumps when the
% setup is touched (LED button), not with time. So the baseline is a constant per trial (or per stretch).
base_opts = struct();
base_opts.mode   = 'none';            % 'trial' = one constant per trial (median of its floor); 'segments' = one per
                                      % stretch between the times of breaks; 'none' = ADC as read
base_opts.breaks = {'20261116_1100', 400};   % ('segments') {'part of a code', [t1 t2 ...]; ...} [s after the LED, not
                                      % after t_start: they are moved to the analysis axis inside adc_baseline]
base_opts.manual = {};                % baseline set by hand [ADC counts]: {'part of a code', counts; ...}

% ---- Jam / free classification (figures 1, 9-12, 15, 16) ----
jam_opts = struct();
jam_opts.threshold_type = 'manual';   % 'manual' = u = threshold for every trial; 'relative' = threshold_rel x median V
jam_opts.threshold      = 0.35;       % [mm/s] ('manual')
jam_opts.threshold_rel  = 0.5;        % fraction of the median V of each trial ('relative')
jam_opts.smooth_s       = 2.5;        % moving average of V before classifying [s]
jam_opts.min_dur_s      = 0;          % jam / free stretches shorter than this are not used in figures 9-10 [s]

% ---- Robots at the wall (figures 13 and 14) ----
wall_opts = struct();
wall_opts.criterion  = 'touching';    % 'touching' = centre within margin_mm of the contact radius at its angle (needs
                                      % positions); 'layer' = first ring (n_pared of VP_<code>_conjunto.csv)
wall_opts.margin_mm  = 1.5;           % ('touching') tolerance [mm]
wall_opts.robot_d_mm = 33;            % robot body diameter [mm] (first ring = r ≥ r_contact - D/2)

set_figure_defaults(general.docked);

%% ============================================ DATA ============================================
% Reads the trials (only when the request changes) and computes everything the figures share, in struct A.
if iscell(trial_set), trial_codes = trial_set;
elseif isfield(trial_sets, trial_set), trial_codes = trial_sets.(trial_set);
else, error('Unknown trial set "%s". Available: %s', trial_set, strjoin(fieldnames(trial_sets), ', '));
end
request = {trial_codes, general.duration_min, general.t_start_s};
if ~exist('E_raw', 'var') || ~exist('E_request', 'var') || ~isequal(E_request, request) || ~isfield(E_raw, 'fila_rob') || ~isfield(E_raw, 'adc_cuadro') ...
        || (general.read_positions && any(arrayfun(@(e) isempty(e.x), E_raw)))
    E_raw = load_trials(trial_codes, general.duration_min * 60, general.read_positions, general.t_start_s);
    E_request = request;
end
T = make_trials(E_raw, general.label_date);                  % English names, labels, wall layer
style = make_style(T, general, saving);                      % colours, legend, save function
A = struct('dG', dG_opts);
[T.G, T.G_frame, T.G_measured, T.G_frame_measured] = deal([]);   % nothing in uS until adc_to_G
% ---- on the ADC [counts] ----
A.drift = G_floor_windows(T, floor_opts);                    % no-contact floor per window [counts]
[T, A.drift] = adc_baseline(T, A.drift, base_opts);          % T.counts = ADC - baseline [counts]
[T, A.C_floor] = adc_contact_floor(T, contact_opts);         % contact floor [counts]
asym_key = {'adc', trial_codes, general.duration_min, general.t_start_s, contact_opts, dG_opts, base_opts, {A.drift.base}};
if ~exist('asym', 'var') || ~isfield(asym, 'key') || ~isequal(asym.key, asym_key)   % only when its inputs change
    asym = adc_skewness_sweep(T, dG_opts);  asym.key = asym_key;   % skewness of ΔADC (no units: = skewness of ΔG)
end
A.asym = asym;
[A.dT_max, A.asym_max] = max_skewness_window(asym, dG_opts); % ΔT of maximum skewness of the set
A.jam = jam_threshold(T, jam_opts);                          % smoothed speed and jam threshold
[A.n_wall, A.wall_label] = wall_robots(T, wall_opts);        % robots at the wall in every frame
% ---- results to G [uS] = counts x K (R_FEEDBACK of calibracion.csv) ----
[T, A] = adc_to_G(T, A);                                     % T.G, T.G_frame, A.G_floor [uS], A.has_G, A.G_max

% %% 1. Distribution of V
% s = struct();
% s.n_bins = 60;                      % number of bins
% s.log_x  = true;                    % true = log bins, y = fraction of the time (jam peak ~0.1 and free peak ~1 mm/s)
% fig_V_distribution(T, A, s, style);
% 
% %% 2. 1 - F(V): tail of the distribution of V
% s = struct();
% s.normalize = false;                % true = V / <V> of each trial (shape only); false = V [mm/s]
% fig_V_ccdf(T, A, s, style);
% 
% %% 3. Distribution of the kinetic energy per frame (translation, rotation, total)
% s = struct();
% s.n_bins      = 60;                 % log bins between the 0.1 and 99.9 percentiles of all the values
% s.diameter_mm = 33;                 % robot body diameter [mm]
% s.k_inertia   = 0.5;                % I / m = k R^2 (0.5 = uniform disc)
% fig_energy_distribution(T, A, s, style);
% 
% %% 4. Occupancy of the arena (robots/cm², time average)
% if any(arrayfun(@(e) isempty(e.x), T))   % positions not read in DATA: read them once and keep them
%     if ~exist('E_pos', 'var') || ~exist('E_pos_request', 'var') || ~isequal(E_pos_request, request)
%         E_pos = load_trials(trial_codes, general.duration_min * 60, true, general.t_start_s);  E_pos_request = request;
%     end
%     T = add_positions(T, E_pos);
% end
% s = struct();
% s.cell_mm    = 2.5;                 % cell size [mm]
% s.arena_d_mm = 185;                 % inner diameter of the arena [mm]
% fig_occupancy(T, A, s, style);
% 
% %% 5. Survival function of G: P(G ≥ g), only g above the contact floor
% fig_G_survival(T, A, struct(), style);

%% 6. Skewness of ΔG = G(t + ΔT) - G(t) vs ΔT (dG_opts.stride)
fig_skewness_dG(T, A, struct(), style);

%% 7. Histogram of ΔG: ΔT of maximum skewness (top) and ΔT set by hand (bottom)
s = struct();
s.n_bins = 60;                      % bins over ±(99.9th percentile of |ΔG| of every trial)
fig_dG_histogram(T, A, s, style);

% %% 8. 2D histogram of V vs G, frames with contact (one panel per trial, same colour scale)
% s = struct();
% s.cells = [25 20];                  % cells [G V]: fewer cells = more frames per cell = less Poisson noise
% fig_hist2d_V_G(T, A, s, style);
% 
% %% ======================================= JAMS VS FREE FLOW =======================================
% %% Jam / free classification (run before figures 9, 10 and 15)
% A.state = classify_jams(T, A.jam);  % every frame and sensor sample: jam (Vs < u) / free (Vs > u)
% 
% %% 9. P(G ≥ g) in free flow and in jams
% s = struct();
% s.normalize = false;                % true = g = G / <G> of each trial (dimensionless, as Colantuono et al. fig. 3)
% fig_jam_G_survival(T, A, s, style);
% 
% %% 10. Quantiles of G in jams vs free flow (Q-Q)
% s = struct();
% s.normalize = true;                 % true = g = G / <G> of each trial (same factor on both axes)
% fig_jam_G_qq(T, A, s, style);
% 
% %% =================================== JAM AND FREE-FLOW TIMES ===================================
% %% Times (run before figures 11 and 12)
% s = struct();
% s.tau_th        = 0;                % [s] a jam shorter than this is not a jam (the paper's τ_th)
% s.free_min_s    = 0;                % [s] free stretches shorter than this between two jams are joined to the jam
% s.include_edges = false;            % false = stretches cut by the start / end of the record or a video gap left out
% A.times = jam_times(T, A.jam, s);
% 
% %% 11. Survival function of t: P(t ≥ τ), log-log (as Colantuono et al. fig. 1c)
% s = struct();
% s.t_type = 'slow_episodes';         % 'slow_episodes' = duration of every slow episode; 'between_jams' = start to start
% fig_t_survival(T, A, s, style);
% 
% %% 12. Survival function of the burst duration: P(T_b ≥ τ)
% fig_burst_survival(T, A, struct(), style);
% 
% %% ==================================== ONE VALUE PER TRIAL ====================================
% %% 13. Per trial: <E_rot> / <E_tr> and mean number of robots at the wall
% s = struct();
% s.diameter_mm = 33;                 % robot body diameter [mm] (as in figure 3)
% s.k_inertia   = 0.5;                % I / m = k R^2 (0.5 = uniform disc)
% fig_energy_wall_per_trial(T, A, s, style);
% 
% %% 14. G vs number of robots at the wall, frame by frame
% s = struct();
% s.min_frames = 50;                  % numbers of robots at the wall seen in fewer frames are not drawn
% s.floor_counts = 0.5;               % contact floor of the bottom panel [ADC counts above the baseline] (own, not contact_opts)
% fig_G_vs_wall(T, A, s, style);
% 
% %% 15. Occupancy of the arena: total, in free flow and in jams (needs "Jam / free classification" and section 4)
% s = struct();
% s.cell_mm    = 5;                   % cell size [mm]: larger than figure 4 because the jam maps have few frames
% s.arena_d_mm = 185;                 % inner diameter of the arena [mm]
% fig_occupancy_states(T, A, s, style);
% 
% %% 16. Mean speed vs time: V(t)
% s = struct();
% s.smooth_s = 30;                    % moving average [s] (0 = raw, one point per frame: very noisy)
% fig_V_time(T, A, s, style);
% 
% %% 17. No-contact floor of G: along each trial (left) and between trials (right)
% s = struct();
% s.log_y = true;                       % log y: between trials the floor goes from ~0.005 to ~1.3 counts
% fig_G_floor(T, A, s, style);
% 
% %% 18. Drift of the no-contact floor of G: one panel per trial (window = floor_opts.window_s)
% s = struct();
% s.units  = 'counts';                  % 'counts' = ADC counts (compares trials with different K); 'uS' = x K of each trial
% s.log_y  = false;                     % true = log y
% s.same_y = false;                     % true = same y range in every panel (floors go from ~0.005 to ~1.8 counts)
% fig_G_drift(T, A, s, style);
