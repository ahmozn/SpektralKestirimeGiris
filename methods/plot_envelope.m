function plot_envelope(filename, Fs)
    data = load(filename);
    fields = fieldnames(data);  % ['DE','FE']

    for i = 1:min(2,length(fields))
        signal_name = fields{i};
        signal = data.(signal_name);

        % Bandpass filtresi (örnek: 500-5000 Hz)
        bpFilt = designfilt('bandpassiir','FilterOrder',4, ...
                 'HalfPowerFrequency1',500,'HalfPowerFrequency2',5000, ...
                 'SampleRate',Fs);
        filtered_signal = filtfilt(bpFilt, signal);

        % Zarf analizi
        env_signal = abs(hilbert(filtered_signal));

        % FFT zarf
        L = length(env_signal);
        Y = fft(env_signal);
        P2 = abs(Y/L);
        P1 = P2(1:floor(L/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = Fs*(0:floor(L/2))/L;

        % Grafik
        figure;
        plot(f,P1)
        title(sprintf('Envelope Spectrum of %s in %s',signal_name,filename))
        xlabel('Frequency (Hz)')
        ylabel('Amplitude')

        % FIG olarak kaydet
        [~,name,~] = fileparts(filename);
        savefig(gcf, [name '_' signal_name '_envelope.fig'])
    end
end