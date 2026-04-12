dosyalar = {
    'Normal_0.mat','Normal_1.mat','Normal_2.mat','Normal_3.mat','IR007_0.mat','IR007_1.mat','IR007_2.mat','IR007_3.mat','IR014_0.mat','IR014_1.mat','IR014_2.mat','IR014_3.mat','IR021_0.mat','IR021_1.mat','IR021_2.mat','IR021_3.mat','IR028_0.mat','IR028_1.mat','IR028_2.mat','IR028_3.mat'};
for i = 1:length(dosyalar)
    % Her dosya için en "belalı" x örneği bulup grafiğini açar
    analiz_otomatik(dosyalar{i}, 'DE', 12000, 12000, 5);
    analiz_otomatik(dosyalar{i}, 'FE', 12000, 12000, 5);
end