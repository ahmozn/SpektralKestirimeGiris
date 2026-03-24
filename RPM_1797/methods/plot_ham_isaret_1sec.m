function plot_ham_isaret_1sec(filename, Fs)
    if nargin < 2, Fs = 12000; end 
    
    data = load(filename);
    fields = fieldnames(data);
    % Sadece DE ve FE içeren sinyalleri yakala
    target_fields = fields(contains(fields, '_DE_') | contains(fields, '_FE_'));
    
    if isempty(target_fields)
        return;
    end

    num_samples = Fs; % 1 saniye = Fs kadar örnek

    for i = 1:length(target_fields)
        % Her sinyal için yeni bir figür aç
        figure('Name', ['Raw Signal (' target_fields{i} '): ' filename], 'Color', 'w');
        
        sig_full = data.(target_fields{i});
        len = length(sig_full);
        
        % Sinyalin ortasından 1 saniyelik kesit al
        if len > num_samples
            start_idx = floor(len/2) - floor(num_samples/2);
            signal = sig_full(start_idx : start_idx + num_samples - 1);
        else
            signal = sig_full;
        end
        
        % Zaman ekseni (saniye)
        t = (0:length(signal)-1) / Fs;
        
        % Çizim
        plot(t, signal);
        
        title(target_fields{i}, 'Interpreter', 'none');
        xlabel('Zaman (sn)');
        ylabel('Genlik (g)');
        grid on;
        axis tight;
        
        % FIG olarak kaydetmek istersen (isteğe bağlı)
        savefig(gcf, [target_fields{i} '_raw.fig']);
    end
end