function E = cargar_datos(ensayos, duracion_s, leer_robots)
% CARGAR_DATOS  Kept so figuras.m and older scripts keep working: the code now lives in funciones/ (one function per
% file). New code should call those functions directly.
%   E = cargar_datos(ensayos, duracion_s, leer_robots)   -> load_trials (funciones/datos)
%   cargar_datos('R_feedback')   -> table R_FEEDBACK list vs firmware (r_feedback_table)
%   cargar_datos('exportar')     -> @export_figure          (funciones/util)
%   cargar_datos('estilos')      -> @(E, linea_por_modo) trial_styles({E.modo}, linea_por_modo)
%   cargar_datos('leyenda')      -> @legend_by_mode
%   cargar_datos('estados')      -> @classify_states        (funciones/calculos)
%   cargar_datos('incrementos')  -> @state_increments
    addpath(genpath(fullfile(fileparts(mfilename('fullpath')), 'funciones')));
    if ischar(ensayos)
        switch ensayos
            case 'R_feedback',  E = r_feedback_table();                              return
            case 'exportar',    E = @export_figure;                                  return
            case 'estilos',     E = @(E, varargin) trial_styles({E.modo}, varargin{:}); return
            case 'leyenda',     E = @legend_by_mode;                                 return
            case 'estados',     E = @classify_states;                                return
            case 'incrementos', E = @state_increments;                               return
        end
    end
    if nargin < 2, duracion_s = Inf; end
    if nargin < 3, leer_robots = true; end
    E = load_trials(ensayos, duracion_s, leer_robots);
end
