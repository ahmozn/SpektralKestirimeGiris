function slice_and_save(sourceFile, targetFile, targetField, startIdx, endIdx)
    % Veriyi yükle
    dataStruct = load(sourceFile);
    
    % İstediğin alan struct içinde var mı diye check at
    if ~isfield(dataStruct, targetField)
        error('Patladık usta: %s dosyasının içinde "%s" diye bir değişken yok!', sourceFile, targetField);
    end
    
    % Senin belirttiğin spesifik değişkeni çek (Dynamic field name)
    fullData = dataStruct.(targetField);
    
    % Slicing (Satır bazlı kesme)
    slicedData = fullData(startIdx:endIdx, :);
    
    % Yeni dosyaya dump et
    save(targetFile, 'slicedData');
    
    fprintf('İşlem cillop: %s içindeki %s -> %s [%d:%d]\n', ...
            sourceFile, targetField, targetFile, startIdx, endIdx);
end