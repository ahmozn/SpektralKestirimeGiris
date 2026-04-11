function plot_bearing_spectrum(filename, Fs)
    data = load(filename);
    fields = fieldnames(data);  % ['DE','FE']

    for i = 1:min(2,length(fields))
        signal_name = fields{i};
        signal = data.(signal_name);

        % FFT
        L = length(signal);
        Y = fft(signal);
        P2 = abs(Y/L);
        P1 = P2(1:floor(L/2)+1);
        P1(2:end-1) = 2*P1(2:end-1);
        f = Fs*(0:floor(L/2))/L;

        % Grafik
        figure;
        plot(f,P1)
        title(sprintf('FFT Spectrum of %s in %s',signal_name,filename))
        xlabel('Frequency (Hz)')
        ylabel('Amplitude')

        % Pikleri bul ve ekrana yazdır
        [~, locs] = findpeaks(P1,f,'MinPeakHeight',0.1*max(P1));
        disp(['Detected peaks in ', signal_name, ' (Hz):']);
        disp(locs);

        % FIG olarak kaydet
        [~,name,~] = fileparts(filename);
        savefig(gcf, [name '_' signal_name '_spectrum.fig'])
    end
end