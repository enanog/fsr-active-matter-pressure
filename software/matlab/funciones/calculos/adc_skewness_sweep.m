function asym = adc_skewness_sweep(T, o)
% ADC_SKEWNESS_SWEEP  Skewness (bias-corrected) of ΔADC = counts(t) - counts(t - ΔT) of every trial for a range of ΔT:
% skewness_sweep run on T(i).counts. The skewness has no units, so it is also the skewness of ΔG (K only scales ΔG).
% Settings: the same as skewness_sweep (o = ΔG settings of the panel). asym.dT [s], asym.s (trials x windows).
    for i = 1:numel(T), T(i).G = T(i).counts; end     % local copy: skewness_sweep reads the field G
    asym = skewness_sweep(T, o);
end
