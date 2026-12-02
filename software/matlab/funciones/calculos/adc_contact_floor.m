function [T, C_floor] = adc_contact_floor(T, o)
% ADC_CONTACT_FLOOR  Contact floor in ADC counts, the same for every trial (it does not depend on R_FEEDBACK):
% C_floor(i) = max(o.floor_counts, 0.005) counts. 0.005 counts = resolution of the floor (half a bin of the histogram
% of G_floor_windows): less than that is the same as 0. Below it = no contact: T(i).counts and T(i).counts_frame are
% left as they are (o.below_floor = 'exclude': the figures keep them out of log axes) or set to 0 ('zero').
% Settings (o = contact settings of the panel): floor_counts = 0.5, below_floor = 'exclude'
    o = with_defaults(o, struct('floor_counts', 0.5, 'below_floor', 'exclude'), 'adc_contact_floor');
    if ~any(strcmp(o.below_floor, {'exclude', 'zero'})), error('below_floor must be ''exclude'' or ''zero''.'); end
    floor_counts = max(o.floor_counts, 0.005);
    C_floor = repmat(floor_counts, 1, numel(T));
    for i = 1:numel(T)
        c = T(i).counts(isfinite(T(i).counts));
        if isempty(c), continue; end
        fprintf('%s: contact floor %g ADC counts; %.1f %% of the samples below it (no contact)\n', ...
                T(i).code, floor_counts, 100 * mean(c < floor_counts));
        if strcmp(o.below_floor, 'zero')               % NaN (outside the analysed spans) stays NaN
            T(i).counts(T(i).counts < floor_counts) = 0;
            T(i).counts_frame(T(i).counts_frame < floor_counts) = 0;
        end
    end
end
