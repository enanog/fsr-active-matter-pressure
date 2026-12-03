function PS = pulse_steps(L, pulses, o)
% PULSE_STEPS  Does the no-contact floor jump when the LED button is pressed? For every pulse the floor [counts] in a
% window before it and after it (o.margin_s from the pulse, o.window_s long, median of the samples < contact_counts).
% Settings: window_s = 60, margin_s = 3, contact_counts = 0.5, block_s = 10, min_block_samples = 20,
%           min_step = 0.005 counts (about 2 ADC quanta of the row average), z_min = 3, max_contact = 0.05
% PS(k): k, t [s], pre / post (floor), d = post - pre, se_pre / se_post, z = d / sqrt(se_pre^2 + se_post^2),
%   contact_pre / contact_post (fraction of samples >= contact_counts), p10_pre / p10_post / d_p10 (10 percentile of all
%   samples: robust to contacts), during (floor inside the pulse), d_led = during - pre,
%   contaminated (a side has more than max_contact of contact: the median is not the floor there),
%   step (clean pulse with |d| >= min_step and |z| >= z_min)
    o = with_defaults(o, struct('window_s', 60, 'margin_s', 3, 'contact_counts', 0.5, 'block_s', 10, ...
        'min_block_samples', 20, 'min_step', 0.005, 'z_min', 3, 'max_contact', 0.05), 'pulse_steps');
    n = size(pulses, 1);
    PS = struct('k', num2cell(1:n));
    tend = L.t(end);
    for k = 1:n
        a = pulses(k, 1);  e = pulses(k, 2);  PS(k).t = a;
        [pre, sd1, nb1, cp1, q1] = side(L, max(0, a - o.margin_s - o.window_s), a - o.margin_s, o);
        [post, sd2, nb2, cp2, q2] = side(L, e + o.margin_s, min(tend, e + o.margin_s + o.window_s), o);
        PS(k).pre = pre;  PS(k).post = post;  PS(k).d = post - pre;
        PS(k).se_pre = sd1 / sqrt(nb1);  PS(k).se_post = sd2 / sqrt(nb2);
        PS(k).z = PS(k).d / sqrt(PS(k).se_pre^2 + PS(k).se_post^2);
        PS(k).contact_pre = cp1;  PS(k).contact_post = cp2;
        PS(k).p10_pre = q1;  PS(k).p10_post = q2;  PS(k).d_p10 = q2 - q1;
        x = L.adc(L.t >= a & L.t <= e);  x = x(x < o.contact_counts);
        PS(k).during = median(x);  PS(k).d_led = PS(k).during - pre;
        PS(k).contaminated = (cp1 > o.max_contact) || (cp2 > o.max_contact);
        PS(k).step = ~PS(k).contaminated && abs(PS(k).d) >= o.min_step && abs(PS(k).z) >= o.z_min;
    end
end

function [level, sd, nb, cfrac, p10] = side(L, t0, t1, o)
    level = NaN;  sd = NaN;  nb = 0;  cfrac = NaN;  p10 = NaN;
    if t1 - t0 < o.block_s, return; end                         % shorter than one block: no usable window
    m = L.t >= t0 & L.t < t1;
    c = L.adc(m);
    [sd, nb, level] = block_medians(L.t(m), c, t0, t1, o.block_s, o.min_block_samples, o.contact_counts);
    cfrac = mean(c >= o.contact_counts);  p10 = pct(c, 0.10);
end
