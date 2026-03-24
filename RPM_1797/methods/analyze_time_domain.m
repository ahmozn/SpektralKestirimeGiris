function analyze_time_domain(filename, Fs)
    % Dosyayı yükle
    data = load(filename);
    fields = fieldnames(data);  % ['DE','FE']

    for i = 1:min(2,length(fields))
        signal_name = fields{i};
        signal = data.(signal_name);

        % Zaman ekseni (saniye)
        t = (0:length(signal)-1)/Fs;

        % Temel istatistikler
        avg = mean(signal);
        rms_val = rms(signal);
        max_val = max(signal);
        min_val = min(signal);
        std_val = std(signal);

        % İstatistikleri ekrana yazdır
        disp(['Time-domain statistics for ', signal_name, ' in ', filename]);
        fprintf('Mean: %.4f | RMS: %.4f | Max: %.4f | Min: %.4f | Std: %.4f\n', ...
            avg, rms_val, max_val, min_val, std_val);

        % Grafik
        figure;
        plot(t, signal)
        title(sprintf('Time-domain Signal of %s in %s',signal_name,filename))
        xlabel('Time (s)')
        ylabel('Amplitude')

        % FIG olarak kaydet
        [~,name,~] = fileparts(filename);
        savefig(gcf, [name '_' signal_name '_ham-isaret.fig'])
    end
end