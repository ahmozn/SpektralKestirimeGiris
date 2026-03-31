function features = get_bearing_features(signal)
    % İstatistiksel öznitelikler (Toolbox gerektirmez)
    
    % 1. RMS
    features.rms_val = sqrt(mean(signal.^2));
    
    % 2. Kurtosis
    features.kurt_val = kurtosis(signal); % Bu core MATLAB'da var (Stats toolbox yoksa bile çalışır)
    
    % 3. Peak-to-Peak (pk2pk yerine manuel)
    features.p2p_val = max(signal) - min(signal);
    
    % 4. Crest Factor
    features.crest_factor = max(abs(signal)) / features.rms_val;
end