function root = project_root()
% PROJECT_ROOT  Folder of the repository: the first folder above this file with datos/video or datos/presion (a plain
% 'datos' is not enough: software/matlab/funciones/datos is a folder of functions, not the data).
    root = fileparts(mfilename('fullpath'));
    while ~(isfolder(fullfile(root, 'datos', 'video')) || isfolder(fullfile(root, 'datos', 'presion')))
        parent = fileparts(root);
        if strcmp(parent, root), error('Repository root (a folder with datos/video or datos/presion) not found above %s.', mfilename('fullpath')); end
        root = parent;
    end
end
