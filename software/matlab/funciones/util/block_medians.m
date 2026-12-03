function [sd, nb, level] = block_medians(t, c, t0, t1, block_s, min_n, contact)
% BLOCK_MEDIANS  Window-to-window noise of the floor: median of the no-contact samples (c < CONTACT) of every block of
% BLOCK_S seconds inside [t0, t1) (blocks with fewer than MIN_N samples are skipped).
%   sd     standard deviation of the block medians [counts] (NaN with fewer than 3 blocks)
%   nb     number of blocks used
%   level  median of the no-contact samples of the whole window
    ed = t0:block_s:t1;  md = [];
    for i = 1:numel(ed) - 1
        x = c(t >= ed(i) & t < ed(i + 1));  x = x(x < contact);
        if numel(x) >= min_n, md(end + 1) = median(x); end %#ok<AGROW>
    end
    nb = numel(md);  sd = NaN;
    if nb >= 3, sd = std(md); end
    x = c(t >= t0 & t < t1);  level = median(x(x < contact));
    if isempty(level), level = NaN; end
end
