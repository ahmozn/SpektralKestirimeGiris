function plot_ham_isaret(filename)
    % Veriyi yükle
    data = load(filename);
    fields = fieldnames(data);
    
    % Sadece DE ve FE içeren alanları filtrele
    target_fields = fields(contains(fields, '_DE_') | contains(fields, '_FE_'));
    
    if isempty(target_fields)
        fprintf('%s dosyasında DE veya FE verisi bulunamadı.\n', filename);
        return;
    end

    % Grafik penceresi oluştur
    figure('Name', ['Raw Signals: ' filename], 'Color', 'w');
    num_plots = length(target_fields);

    for i = 1:num_plots
        signal_name = target_fields{i};
        signal = data.(signal_name);
        
        % Alt alta çizim yap (subplot)
        subplot(num_plots, 1, i);
        
        % Sinyalin tamamı çok uzunsa (örneğin ilk 5000 örneği çizmek daha net görünür)
        % plot(signal(1:min(5000, length(signal)))); 
        plot(signal); 
        
        title(sprintf('Raw Time Signal: %s', signal_name), 'Interpreter', 'none');
        xlabel('Sample Index');
        ylabel('Amplitude (g)');
        grid on;
        
        % Eksenleri biraz sıkılaştır
        axis tight;
    end
    
    % FIG olarak kaydet
    [~, name, ~] = fileparts(filename);
    savefig(gcf, [name '_raw_signals.fig']);
end