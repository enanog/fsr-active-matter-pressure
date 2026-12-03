%% control_vacio.m  -  control run with the pressure sensor only (no video): does the no-contact floor of the ADC change
% with the LED button, with the robots on the sensor, or with time?
% Protocol (14 LED pulses of 5 s; stretch k = from the end of pulse k to the start of pulse k+1, with the state written at k):
%   1 start (empty)  2 adding sleeping robots  3 robots added  4 OMIT (robots fell)  5 running  6 paused
%   7 OMIT (running, two removed)  8 running  9 paused  10 running (switched on ~10 s before the LED)  11 paused
%   12 removing robots  13 empty  14 end
% Everything is in ADC counts (as read, no baseline); G [uS] = counts x K only for the right axes and the tables.
% Functions used (funciones/): read_control_log, control_stages, stage_floor, G_floor_windows, pulse_steps, floor_scan,
% control_diagnosis and fig_control_series / _stages / _pulses / _steps. Ctrl+Enter runs one section, F5 everything.
%   Figures:  1 control_series (whole run)   2 control_stages (floor per stretch)   3 control_pulses (one panel per pulse)
%             4 control_steps (scan of the floor + change at each pulse)

clc; clear; close all;

%% ================================ SETTINGS ================================
here = fileparts(mfilename('fullpath'));
if isempty(here) || ~isfolder(fullfile(here, 'funciones')), here = fileparts(which('control_vacio')); end
addpath(genpath(fullfile(here, 'funciones')));
root = project_root();

control = struct();
control.file         = fullfile(root, 'Experimento vacio', 'teleplot_2026-12-1_16-17.csv');
control.r_feedback   = 10000;        % [ohm] R_FEEDBACK of the run (every log since 30/10 is 10 kOhm)
control.docked       = true;         % true = every figure as a tab of the same docked group

% Stretches (see control_stages): margins around the LED pulses and what to cut at the end of a stretch
stage_opts = struct();
stage_opts.margin_after_s  = 15;     % [s] dropped after the end of a pulse (button, hand on the breadboard)
stage_opts.margin_before_s = 3;      % [s] dropped before the next pulse
stage_opts.early_s         = [0 0 0 0 0 0 0 0 15 0 0 0 0];   % [s] extra cut at the end of each stretch: robots switched on ~10 s before pulse 10
stage_opts.omit            = [2 4 7 12];   % stretches left out (number k = between pulse k and k+1): 2 = adding robots by hand,
                                                % 4 = robots switched on and some fall, 7 = robots taken out and put back while
                                                % running, 12 = robots taken out by hand. [] = leave none out

% Floor (same criterion as G_floor_windows / adc_baseline: mode of the samples under cap_counts, bins of 0.01)
floor_opts = struct();
floor_opts.window_s    = 30;         % [s] windows of the floor in time (figure 1, drift)
floor_opts.cap_counts  = 5;
floor_opts.min_fraction = 0.1;

contact_counts = 0.5;                % [counts] a sample at or above this is contact (the no-contact floor is below it)
min_step       = 0.005;              % [counts] smaller differences are not called a change (~2 quanta of the row average)

pulse_opts = struct('window_s', 60, 'margin_s', 3, 'min_step', min_step, 'z_min', 3);
scan_opts  = struct('bin_s', 5, 'win_s', 60, 'min_step', 0.008, 'n_peaks', 6, 'near_s', 20);

saving = struct();
saving.on         = true;            % true: figures and tables -> <folder>/<name>.<format>
saving.folder     = fullfile(root, 'Experimento vacio', 'figuras');
saving.formats    = {'.png'};
saving.resolution = 300;

%% ================================ DATA ================================
set_figure_defaults(control.docked);
cal = sensor_config(root, 'control_vacio');                          % v_ref, v_exc, adc_fs (defaults: no json for this run)
K = cal.v_ref * 1e6 / (cal.adc_fs * cal.v_exc * control.r_feedback); % [uS / count]
fprintf('R_FEEDBACK = %g kOhm  ->  K = %.4f uS/count\n', control.r_feedback / 1e3, K);

L = read_control_log(control.file);
fprintf('%s: %d samples, %.1f min, %d LED pulses, %d SYNC marks\n', control.file, numel(L.t), L.t(end) / 60, size(L.pulses, 1), numel(L.sync));
fprintf('LED pulses [s]: %s\n', mat2str(L.pulses(:, 1)', 6));

S  = control_stages(L.pulses, stage_opts);
R  = stage_floor(L, S, struct('contact_counts', contact_counts));
Tw = struct('ts', L.t, 'offset', 0, 'adc', L.adc);                   % G_floor_windows reads a trial struct
W  = G_floor_windows(Tw, floor_opts);                                % windows of the floor [counts], t = window centres [s]
PS = pulse_steps(L, L.pulses, pulse_opts);
SC = floor_scan(L, L.pulses, scan_opts);

out_dir = '';
if saving.on
    out_dir = saving.folder;  if ~isfolder(out_dir), mkdir(out_dir); end
    fprintf('Figures and tables are saved in %s\n', out_dir);
end
style = struct();
style.save = @(name) save_control_figure(name, out_dir, saving);

% ---- Table 1: per stretch ----
fprintf('\n%-12s %-8s %7s %8s | %7s %7s %7s %7s | %7s %7s | %7s %7s | %9s\n', 'stretch', 'kind', 'dur[s]', 'n', 'mode', 'median', 'p10', 'p90', 'sd', 'sd_blk', 'cont[%]', 'clip0[%]', 'G med[uS]');
for k = 1:numel(R)
    mark = ''; if R(k).omit, mark = ' (omit)'; end
    fprintf('%-12s %-8s %7.0f %8d | %7.4f %7.4f %7.4f %7.4f | %7.4f %7.4f | %7.1f %7.1f | %9.5f%s\n', S(k).short, R(k).kind, R(k).dur, R(k).n, ...
        R(k).mode, R(k).med, R(k).p10, R(k).p90, R(k).sd, R(k).sd_block, 100 * R(k).contact, 100 * R(k).clip0, R(k).med * K, mark);
end

% ---- Table 2: per LED pulse (60 s of floor before and after) ----
fprintf('\n%5s %8s | %8s %8s %8s %7s | %8s %8s | %8s %8s | %s\n', 'pulse', 't[s]', 'pre', 'post', 'd', 'z', 'cont_pre', 'cont_pos', 'd_p10', 'd_led', 'flag');
for k = 1:numel(PS)
    if PS(k).step, flag = 'STEP'; elseif PS(k).contaminated, flag = 'contact'; elseif isfinite(PS(k).d), flag = 'clean'; else, flag = 'no window'; end
    fprintf('%5d %8.1f | %8.4f %8.4f %+8.4f %7.1f | %7.1f%% %7.1f%% | %+8.4f %+8.4f | %s\n', k, PS(k).t, PS(k).pre, PS(k).post, PS(k).d, PS(k).z, ...
        100 * PS(k).contact_pre, 100 * PS(k).contact_post, PS(k).d_p10, PS(k).d_led, flag);
end

control_diagnosis(S, R, PS, SC, L, struct('min_step', min_step));

if saving.on
    writetable(struct2table(R), fullfile(out_dir, 'control_stages.csv'));
    writetable(struct2table(PS), fullfile(out_dir, 'control_pulses.csv'));
end

%% ---- Figure 1: the whole run ----
s = struct();  s.K = K;
% s.log_ylim = [1e-3 300];  s.lin_ylim = [0 0.1];  s.step = 1;
fig_control_series(L, S, R, W(1), s, style);

%% ---- Figure 2: floor per stretch ----
s = struct();
fig_control_stages(S, R, s, style);

%% ---- Figure 3: one panel per LED pulse ----
s = struct();
% s.pre_s = 60;  s.post_s = 90;  s.bin_s = 2;  s.ylim = [0 0.08];
fig_control_pulses(L, PS, s, style);

%% ---- Figure 4: scan of the floor and change at each pulse ----
s = struct();  s.min_step = min_step;
fig_control_steps(L, PS, SC, s, style);
