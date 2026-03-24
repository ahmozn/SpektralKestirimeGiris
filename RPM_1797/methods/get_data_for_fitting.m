function get_data_for_fitting(filename, Fs, duration)
    % Varsayılan değerler
    if nargin < 2, Fs = 12000; end
    if nargin < 3, duration = 0.1; end % 0.1 saniyelik kesit (değiştirebilirsin)
    
    data = load(filename);
    fields = fieldnames(data);
    
    % Dinamik dosya ismini temizle (Etiketleme için)
    [~, clean_name, ~] = fileparts(filename);
    clean_name = regexprep(clean_name, '[^a-zA-Z0-9]', '_');

    % Hedef alanları bul (DE ve FE)
    de_idx = find(contains(fields, '_DE_'), 1);
    fe_idx = find(contains(fields, '_FE_'), 1);
    
    num_samples = floor(duration * Fs); 

    % --- DRIVE END (DE) ---
    if ~isempty(de_idx)
        sig_de = data.(fields{de_idx});
        mid = floor(length(sig_de)/2);
        y_de = sig_de(mid - floor(num_samples/2) : mid + floor(num_samples/2) - 1);
        x_de = (0:length(y_de)-1)' / Fs;
        
        % Workspace'e gönder (Örn: x_97_de, y_97_de)
        assignin('base', ['x_' clean_name '_de'], x_de);
        assignin('base', ['y_' clean_name '_de'], y_de(:));
    end
    
    % --- FAN END (FE) ---
    if ~isempty(fe_idx)
        sig_fe = data.(fields{fe_idx});
        mid = floor(length(sig_fe)/2);
        y_fe = sig_fe(mid - floor(num_samples/2) : mid + floor(num_samples/2) - 1);
        x_fe = (0:length(y_fe)-1)' / Fs;
        
        % Workspace'e gönder (Örn: x_97_fe, y_97_fe)
        assignin('base', ['x_' clean_name '_fe'], x_fe);
        assignin('base', ['y_' clean_name '_fe'], y_fe(:));
    end

    fprintf('%s için %g saniyelik kesitler Workspace''e aktarıldı.\n', filename, duration);
end