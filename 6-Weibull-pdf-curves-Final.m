clc;
clear;

% Parameters
shape = 2;
scales = 1:5;
sample_size = 10;

% Generate and plot Weibull PDFs for each scale on the same plot
figure;
hold on;
colors = ['r', 'g', 'b', 'c', 'm'];

for i = 1:length(scales)
    scale = scales(i);
    data = wblrnd(scale, shape, sample_size, 1); % Generate Weibull random numbers
    
    % Fit Weibull distribution and plot PDF
    params = wblfit(data);
    x_values = linspace(0, max(data)*1.5, 100);
    y_values = wblpdf(x_values, params(1), params(2));
    
    plot(x_values, y_values, 'LineWidth', 2, 'DisplayName', ['Scale = ' num2str(scale)], 'Color', colors(i));
end

% Customize plot
xlabel('Data Points');
ylabel('Probability Density');
title('Weibull Distribution (Shape = 2)');
legend('show');
grid on;

hold off;
