
% The Weibull-bays
clc;
clear;

% Specify the directory containing the Excel files
excelDirectoryPath = 'C:\Users\Address\Desktop'; % Adjust this path as needed
excelFileName = 'data.xlsx'; % Name of the Excel file
sheetName = 'Sheet1'; % Name of the sheet in the Excel file

% Read the data from the Excel file
dataTable = readtable(fullfile(excelDirectoryPath, excelFileName), 'Sheet', sheetName);

% Number of samples (number of columns in the table)
n = width(dataTable);

% Initialize cell array to store samples
samples = cell(1, n);

% Extract samples from the table
for i = 1:n
    samples{i} = dataTable{:, i};
end

% Iterate over pairs of samples and perform analysis
for i = 1:n-1
    for j = i+1:n
        % Extract samples
        XX = samples{i};
        YY = samples{j};
        
        % Analyze the samples
        [T1, params_x, params_y] = analyze_samples(XX, YY);
        
        % Analyze the swapped samples
        [T2,  params_y_swapped, params_x_swapped] = analyze_samples(YY, XX);
        Sx=length(XX);
        Sy=length(YY);
        % Compute BIC for both models
        % Number of parameters for T1 model is 2
       % Number of parameters for T2 model is 2
        BIC_T1 = -2 * (T1) + 2 * log(Sx);
        BIC_T2 = -2 * (T2) + 2 * log(Sy);
        
        % Compute Bayes Factor
        BayesFactor = exp((abs(BIC_T2 - BIC_T1)) / 2)-1;
        
        % Report results
        fprintf('Comparing Sample %d and Sample %d\n', i, j);
        fprintf('Bayes Factor:(T1-T2): %.4f\n', BayesFactor);
        
        % Plot if significant (Bayes Factor > 10 or < 0.1)
        if BayesFactor > 10 %|| BayesFactor < 0.1
            % Plot before swapping
            plot_samples(XX, YY, params_x, params_y, i, j, 'Original Order');
            
            % Plot after swapping
            plot_samples(YY, XX, params_y_swapped, params_x_swapped, j, i, 'Swapped Order');
        end
    end
end

% Function to plot samples
function plot_samples(XX, YY, params_x, params_y, i, j, order)
    figure;
    subplot(2, 1, 1);
    hold on;
    plot_weibull(XX, 'g');
    plot_weibull(YY, 'b');
    legend('Weibull PDF of Sample X', 'Weibull PDF of Sample Y');
    title(sprintf('Weibull PDFs for Sample %d and Sample %d (%s)', i, j, order));
    xlabel('Data Points');
    ylabel('Probability Density');
    hold off;

    subplot(2, 2, 3);
    histogram(XX);
    title(sprintf('Histogram of Sample %d', i));
    xlabel('Values');
    ylabel('Frequency');

    subplot(2, 2, 4);
    histogram(YY);
    title(sprintf('Histogram of Sample %d', j));
    xlabel('Values');
    ylabel('Frequency');
end

% Function to plot Weibull PDF
function plot_weibull(data, color)
    [params, ~] = wblfit(data);
    x_values = linspace(min(data), max(data), 100);
    y_values = wblpdf(x_values, params(1), params(2));
    plot(x_values, y_values, color);
end

% Function to perform Weibull analysis on two samples
function [T, params_x, params_y] = analyze_samples(x, y)
    % Sort the samples
    x = sort(x);
    y = sort(y);
    
    % Weibull fit
    [params_x, ~] = wblfit(x);
    [params_y, ~] = wblfit(y);
    n=length(x);
    
    % Compute log likelihood
    %logL = sum(log(wblpdf(x, params_x(1), params_x(2))));
    
    % Compute Weibull likelihood ratio
    WL = wbllike(params_x, x) / wbllike(params_y, y);
    
    % Compute S (sum of log ratios)
    S = sum(log(abs(x ./ y)));
    
    % Compute WCDF ratio
    WCDF = sum(arrayfun(@(xi, yi) wblcdf(xi, params_x(1), params_x(2)) / wblcdf(yi, params_y(1), params_y(2)), x, y));
    
    % Calculate the test statistic T whihc is the modified liklihood
    
      T = abs((log(WL).* n) - ((S.^log(n))) / log(((WCDF)./n)));
end
