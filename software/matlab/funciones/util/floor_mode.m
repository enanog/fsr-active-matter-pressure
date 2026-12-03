function m = floor_mode(c, bin, cap)
% FLOOR_MODE  Most frequent value of C [counts] among the values in [0, CAP), bins of width BIN (centre of the fullest
% bin). The criterion of G_floor_windows. NaN without values. The result is quantised at BIN: use the median of the
% no-contact samples where a finer number is needed.
    c = c(c >= 0 & c < cap);
    if isempty(c), m = NaN; return; end
    [~, k] = max(histcounts(c, 0:bin:cap));
    m = (k - 0.5) * bin;
end
