function [T, A] = adc_to_G(T, A)
% ADC_TO_G  Last step of DATA: everything computed on the ADC goes to G [uS] = counts x K of each trial, with
% K = V_REF * 1e6 / (ADC_FS * V_EXC * R_FEEDBACK) and the R_FEEDBACK of datos/presion/calibracion.csv (load_trials).
% Fills what the figures read:
%   T(i).G_measured, T(i).G_frame_measured   ADC as read x K
%   T(i).G, T(i).G_frame                     counts (after baseline and contact floor) x K
%   A.G_floor = A.C_floor x K [uS];  A.has_G;  A.G_max
    for i = 1:numel(T)
        K = T(i).K;
        T(i).G_measured = T(i).adc * K;     T(i).G_frame_measured = T(i).adc_frame * K;
        T(i).G          = T(i).counts * K;  T(i).G_frame          = T(i).counts_frame * K;
        if ~isempty(T(i).adc)
            fprintf('%s: G = ADC x %.4f µS/count (R_FEEDBACK = %g ohm)\n', T(i).code, K, T(i).R_list);
        end
    end
    A.G_floor = A.C_floor .* [T.K];
    A.has_G = ~arrayfun(@(e) isempty(e.G), T);
    A.G_max = max(arrayfun(@(e) max([e.G; 0]), T));
end
