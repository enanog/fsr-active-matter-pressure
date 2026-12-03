function v = pct(x, p)
% PCT  Percentile P (0..1) of X by linear interpolation between order statistics (no toolbox); NaN if X is empty.
    x = sort(x(isfinite(x)));
    if isempty(x), v = NaN; return; end
    i = (numel(x) - 1) * p + 1;  lo = floor(i);  hi = ceil(i);
    v = x(lo) + (i - lo) * (x(hi) - x(lo));
end
