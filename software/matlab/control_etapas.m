%% control_etapas.m  -  the pressure figures of jamming_figures_adc.m (survival of G, skewness of ΔG, histogram of ΔG), run on
% the stretches between the LED pulses of the sensor-only control run, to compare the stretches (and groups of stretches:
% empty / static robots / running robots) with each other. Every stretch is a "trial" of control_trials, so the figures are
% the same functions as in the panel (funciones/figuras/fig_*.m), unchanged.
% Run control_vacio.m first for the floor-per-stretch figures and the diagnosis of the LED pulses.
%   A  per stretch   (the stretches of the protocol except stage_opts.omit; stretch 1 split at its floor step)
%   B  per group     (empty / static = asleep, paused / running / handling = adding + removing if they are not left out;
%                     stretches one after another)
% Figures (each one for A and for B): 1 survival of G  2 skewness of ΔG vs ΔT  3 histogram of ΔG

clc; clear; close all;

%% ================================ SETTINGS ================================
here = fileparts(mfilename('fullpath'));
if isempty(here) || ~isfolder(fullfile(here, 'funciones')), here = fileparts(which('control_etapas')); end
addpath(genpath(fullfile(here, 'funciones')));
root = project_root();

control = struct();
control.file       = fullfile(root, 'Experimento vacio', 'teleplot_2026-12-1_16-17.csv');
control.r_feedback = 10000;          % [ohm] R_FEEDBACK of the run
control.docked     = true;

stage_opts = struct();               % as in control_vacio.m
stage_opts.margin_after_s  = 15;
stage_opts.margin_before_s = 3;
stage_opts.early_s         = [0 0 0 0 0 0 0 0 15 0 0 0 0];   % robots switched on ~10 s before pulse 10
stage_opts.omit            = [2 3 4 5 6 7 8 9 10 11 12];   % stretches left out (number k = between pulse k and k+1): 2 = adding robots by hand,
                                                % 4 = robots switched on and some fall, 7 = robots taken out and put back while
                                                % running, 12 = robots taken out by hand. [] = leave none out

trial_opts = struct();
trial_opts.omit         = false;            % true = also the stretches left out in stage_opts.omit
trial_opts.cuts         = [1 785];          % [stretch time]: stretch 1 has a floor step at ~785 s (0.045 -> 0.019 counts);
                                            % [] = no cut. 30 s are left out on each side of the cut
trial_opts.cut_margin_s = 30;
trial_opts.step_s       = 0.05;             % sensor grid [s]
trial_opts.adding_is_handling = true;       % stretch 2 (hand puts the robots on the sensor) goes with the removal, not with the static robots

contact_counts = 0.5;                % [counts] contact threshold of the tables

% ΔG = G(t) - G(t - ΔT): same settings as dG_opts of jamming_figures_adc.m
dG_opts = struct();
dG_opts.search     = [0.05 500];     % ΔT swept [s]; each stretch is cut at its own length
dG_opts.log        = true;           % evenly spaced in log ΔT (n values) and log x axis
dG_opts.n          = 300;
dG_opts.step       = 0.05;
dG_opts.max_search = 10;             % the ΔT of maximum skewness is searched up to this [s]
dG_opts.manual     = 2.5;            % ΔT set by hand [s]
dG_opts.stride     = 'grid';
dG_opts.min_n      = 3;

saving = struct();
saving.on         = true;
saving.folder     = fullfile(root, 'Experimento vacio', 'figuras');
saving.formats    = {'.png'};
saving.resolution = 300;

%% ================================ DATA ================================
set_figure_defaults(control.docked);
cal = sensor_config(root, 'control_vacio');
K = cal.v_ref * 1e6 / (cal.adc_fs * cal.v_exc * control.r_feedback);       % [uS / count]
L = read_control_log(control.file);
S = control_stages(L.pulses, stage_opts);
out_dir = '';
if saving.on, out_dir = saving.folder;  if ~isfolder(out_dir), mkdir(out_dir); end, end

runs = {'segments', 'segment'; 'groups', 'group'};
for r = 1:size(runs, 1)
    o = trial_opts;  o.by = runs{r, 2};
    T = control_trials(L, S, K, o);
    style = control_trial_style(T, runs{r, 1}, out_dir, saving);
    A = struct();
    A.has_G = true(1, numel(T));
    A.C_floor = repmat(0.005, 1, numel(T));        % lowest contact floor: the survival curves show the whole distribution
    A.G_floor = A.C_floor * K;                     % [uS]
    A.dG = dG_opts;
    A.asym = skewness_sweep(T, dG_opts);           % skewness of ΔG of every trial (G in uS: the skewness has no units)
    [A.dT_max, A.asym_max] = max_skewness_window(A.asym, dG_opts);
    fprintf('\n=============== %s: %d trials, K = %.4f uS/count ===============\n', upper(runs{r, 1}), numel(T), K);
    C = control_compare(T, A, struct('contact_counts', contact_counts));
    if saving.on, writetable(struct2table(C), fullfile(out_dir, ['control_compare__' runs{r, 1} '.csv'])); end

    % ---- 1. Survival function of G: P(G >= g) over every sample (floor and contacts), log-log ----
    s = struct();  s.contact_only = false;  s.log_x = true;
    fig_G_survival(T, A, s, style);

    % ---- 2. Skewness of ΔG vs ΔT ----
    fig_skewness_dG(T, A, struct(), style);

    % ---- 3. Histogram of ΔG at the ΔT of maximum skewness and at the ΔT set by hand ----
    s = struct();  s.n_bins = 60;
    fig_dG_histogram(T, A, s, style);
end
