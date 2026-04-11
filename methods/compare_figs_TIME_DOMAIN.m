function compare_figs_TIME_DOMAIN(file1, file2)
f1_fig = openfig(file1,'invisible');
ax1 = gca;
lines1 = findobj(ax1,'Type','line');
t = lines1.XData(:);
y1 = lines1.YData(:);

f2_fig = openfig(file2,'invisible');
ax2 = gca;
lines2 = findobj(ax2,'Type','line');
y2 = lines2.YData(:);

if length(y2) ~= length(t)
    y2 = interp1(lines2.XData, lines2.YData, t);
end

figure;
plot(t, y1,'b','LineWidth',1.5); hold on
plot(t, y2,'r','LineWidth',1.5)
xlabel('Time (s)')
ylabel('Amplitude')
legend(file1, file2)
title('Time Domain Comparison')
end