function [best_segment, start_idx] = find_best_segment(raw_signal, windowSize)
    % raw_signal içindeki en yüksek Peak-to-Peak değerine sahip aralığı bulur.
    
    stepSize = 50; % 50'şer kayarak tara (hassasiyet için)
    maxP2P = 0;
    start_idx = 1;
    
    limit = length(raw_signal) - windowSize;
    
    for i = 1 : stepSize : limit
        currentSegment = raw_signal(i : i + windowSize - 1);
        currentP2P = max(currentSegment) - min(currentSegment);
        
        if currentP2P > maxP2P
            maxP2P = currentP2P;
            start_idx = i;
        end
    end
    
    best_segment = raw_signal(start_idx : start_idx + windowSize - 1);
end