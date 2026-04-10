function slice_and_save(sourceFile, targetFile, startIdx, endIdx)
    % Veriyi yükle
    dataStruct = load(sourceFile);
    fields = fieldnames(dataStruct);
    
    % İlk değişkeni çek (Generic yapı)
    rawName = fields{1};
    fullData = dataStruct.(rawName);
    
    % Slicing (Satır bazlı kesme)
    % Not: Veri 2D ise tüm sütunları alır
    slicedData = fullData(startIdx:endIdx, :);
    
    % Yeni dosyaya dump et
    save(targetFile, 'slicedData');
    
    fprintf('İşlem başarılı: %s -> %s [%d:%d]\n', ...
            sourceFile, targetFile, startIdx, endIdx);
end