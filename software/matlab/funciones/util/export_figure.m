function export_figure(fig, base, formats, dpi)
% EXPORT_FIGURE  Saves FIG as BASE.<ext> for every extension in FORMATS (with or without the dot):
%   .png .jpg .tif -> image at DPI;  .pdf .eps .emf -> vector (exportgraphics);  .svg -> vector (print);
%   .fig -> MATLAB figure (savefig). White background whatever the MATLAB theme.
    if ischar(formats) || isstring(formats), formats = cellstr(formats); end
    for k = 1:numel(formats)
        ext = lower(char(formats{k}));
        if ext(1) ~= '.', ext = ['.' ext]; end
        file = [base ext];
        switch ext
            case {'.png', '.jpg', '.jpeg', '.tif', '.tiff'}
                exportgraphics(fig, file, 'Resolution', dpi, 'BackgroundColor', 'white');
            case {'.pdf', '.eps', '.emf'}
                exportgraphics(fig, file, 'ContentType', 'vector', 'BackgroundColor', 'white');
            case '.svg'
                print(fig, file, '-dsvg');
            case '.fig'
                savefig(fig, file);
            otherwise
                warning('Format "%s" not supported: use .png .jpg .tif .pdf .eps .emf .svg or .fig', ext);
                continue
        end
        fprintf('  saved %s\n', file);
    end
end
