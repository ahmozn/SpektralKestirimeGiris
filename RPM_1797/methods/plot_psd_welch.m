function plot_psd_welch(filename, Fs)
    data = load(filename);
    fields = fieldnames(data);  % ['DE','FE']

    for i = 1:min(2,length(fields))
        signal_name = fields{i};
        signal = data.(signal_name);

        % Welch PSD
        [Pxx, f] = pwelch(signal, [], [], [], Fs);

        % Grafik
        figure;
        plot(f, 10*log10(Pxx))
        title(sprintf('PSD(Welch) of %s in %s',signal_name,filename))
        xlabel('Frequency (Hz)')
        ylabel('Power/Frequency (dB/Hz)')

        % FIG olarak kaydet
        [~,name,~] = fileparts(filename);
        savefig(gcf, [name '_' signal_name '_psd.fig'])
    end
end