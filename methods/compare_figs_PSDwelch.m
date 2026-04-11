function compare_figs_PSDwelch(file1, file2)
% İki PSD fig dosyasını karşılaştırır

f1_fig = openfig(file1,'invisible');
ax1 = gca;
lines1 = findobj(ax1,'Type','line');
f = lines1.XData(:);
P1 = lines1.YData(:);

f2_fig = openfig(file2,'invisible');
ax2 = gca;
lines2 = findobj(ax2,'Type','line');
P2 = lines2.YData(:);

% Boyut farkı varsa f1'e interpolate et
if length(P2) ~= length(f)
    P2 = interp1(lines2.XData, lines2.YData, f);
end

figure;
plot(f, P1,'b','LineWidth',1.5); hold on
plot(f, P2,'r','LineWidth',1.5)
xlabel('Frequency (Hz)')
ylabel('Power/Frequency (dB/Hz)')
legend(file1, file2)
title('PSD Comparison')
end