function analyze_all(filename, Fs)
    % Zaman domeni istatistikleri ve ham sinyal
    analyze_time_domain(filename, Fs);

    % FFT
    plot_bearing_spectrum(filename, Fs);

    % PSD (Welch)
    plot_psd_welch(filename, Fs);

    % Zarf analizi
    plot_envelope(filename, Fs);

    disp(['All analyses (DE & FE) completed for ', filename]);
end