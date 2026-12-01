function r = r_feedback_list(root, code)
% R_FEEDBACK_LIST  R_FEEDBACK [ohm] of a trial from datos/presion/calibracion.csv (codigo,r_feedback_ohm,nota): the
% longest code prefix that matches wins; empty value or no row -> NaN.
    r = NaN;
    f = fullfile(root, 'datos', 'presion', 'calibracion.csv');
    if ~isfile(f), return; end
    o = detectImportOptions(f);
    o = setvartype(o, 'codigo', 'string');
    C = readtable(f, o);
    c = strtrim(C.codigo);
    k = find(strlength(c) > 0 & arrayfun(@(p) startsWith(code, p), c));
    if isempty(k), return; end
    [~, j] = max(strlength(c(k)));
    r = C.r_feedback_ohm(k(j));
    if ~(r > 0), r = NaN; end
end
