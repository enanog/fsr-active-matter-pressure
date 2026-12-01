function [key, name] = trial_mode(text)
% TRIAL_MODE  Motion mode from a code <date>_<time>_<robots><MODE>_<minutes> (also found inside a legend text).
% AH = all counterclockwise (left motor), HO = all clockwise (right motor), AL = random; old names: QR/QL -> AH,
% R -> AL. key = '' if TEXT holds no trial code (e.g. 'normal'); name in Spanish ('Antihorario', ...).
    key = '';  name = '';
    text = char(text);
    if isempty(regexp(text, '\d{8}_\d{4}', 'once')), return; end
    m = regexp(text, '\d{8}_\d{4}_\d+([A-Za-z]+)_', 'tokens', 'once');
    if isempty(m), m = ''; else, m = upper(m{1}); end
    switch m
        case {'AH', 'QR', 'QL'}, key = 'AH';   name = 'Antihorario';
        case 'HO',               key = 'HO';   name = 'Horario';
        case {'AL', 'R'},        key = 'AL';   name = 'Aleatorio';
        otherwise,               key = 'otro'; name = 'Sin modo';
    end
end
