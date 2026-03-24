function compare_figs_HAM_ISARET(fig1_name, fig2_name)
    % Klasör adını buraya yaz (Örn: 'results' veya 'output')
    target_folder = 'figs'; 

    % Dosya isimlerini temizle
    [~, name1, ~] = fileparts(fig1_name);
    [~, name2, ~] = fileparts(fig2_name);

    % İlk figürü gizli aç ve veriyi çek
    f1 = openfig(fig1_name, 'invisible');
    ax1 = findobj(f1, 'Type', 'axes');
    line1 = findobj(ax1, 'Type', 'line');
    x1 = line1(1).XData;
    y1 = line1(1).YData;
    
    % İkinci figürü gizli aç ve veriyi çek
    f2 = openfig(fig2_name, 'invisible');
    ax2 = findobj(f2, 'Type', 'axes');
    line2 = findobj(ax2, 'Type', 'line');
    x2 = line2(1).XData;
    y2 = line2(1).YData;

    % Yeni karşılaştırma figürü oluştur
    combined_fig = figure('Color', 'w', 'Name', 'Combined Comparison');
    hold on;
    
    % Çizimler
    plot(x1, y1, 'b', 'DisplayName', name1);
    plot(x2, y2, 'r', 'LineWidth', 0.7, 'DisplayName', name2);
    
    title('Ham İşaret Karşılaştırma (Overlay)');
    xlabel('Zaman (sn)');
    ylabel('Genlik (g)');
    legend('show', 'Interpreter', 'none');
    grid on;
    axis tight;
    
    % Kayıt yolu oluşturma
    save_name = sprintf('ham_isaret_compared_%s_%s', name1, name2);
    full_path = fullfile(target_folder, save_name);
    
    % Kaydet (fig ve png)
    savefig(combined_fig, [full_path '.fig']);
    
    % Temizlik
    close(f1);
    close(f2);
    % close(combined_fig); % Eğer ekranda kalmasın istersen bunu da açabilirsin
end