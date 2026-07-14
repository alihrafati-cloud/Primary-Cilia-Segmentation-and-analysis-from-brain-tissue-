%%%%%%%%%%%%% The weibull-MLE and BIC method,standard statistical method 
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
        data1 = samples{i};
        data2 = samples{j};
        
        % Perform likelihood ratio test and compute BIC
        [BIC_diff, BIC_LL1, BIC_LL2] = compute_bic_difference(data1, data2);
        
        % Display results
       fprintf('BIC for Sample %d: %f\n', i, BIC_LL1);
        fprintf('BIC for Sample %d: %f\n', j, BIC_LL2);
        fprintf('BIC Difference: %f\n', BIC_diff);
        
        % Plotting only if BIC difference > 10
        if BIC_diff > 10
            % Plot Weibull PDFs
            figure;
            subplot(2, 1, 1);
            plot_weibull(data1);
            hold on;
            plot_weibull(data2);
            legend('Sample X', 'Sample Y');
            title(sprintf('Weibull PDFs for Sample %d and Sample %d', i, j));
            hold off;
            
            % Histograms
            subplot(2, 2, 3);
            histogram(data1);
            title(sprintf('Histogram of Sample %d', i));
            xlabel('Values');
            ylabel('Frequency');
            
            subplot(2, 2, 4);
            histogram(data2);
            title(sprintf('Histogram of Sample %d', j));
            xlabel('Values');
            ylabel('Frequency');
        end
    end
end

% Function to plot Weibull PDF
function plot_weibull(data)
    % Fit Weibull distribution
    params = wblfit(data);
    
    % Plot Weibull PDF
    x_values = linspace(min(data), max(data), 100);
    y_values = wblpdf(x_values, params(1), params(2));
    plot(x_values, y_values, 'LineWidth', 2);
    xlabel('Data Points');
    ylabel('Probability Density');
end

% Function to compute BIC difference
function [BIC_diff, BIC_LL1, BIC_LL2] = compute_bic_difference(data1, data2)
    % Fit Weibull distributions
    [params1, ~] = wblfit(data1);
    [params2, ~] = wblfit(data2);
    
    % Log-likelihood functions
    neg_log_likelihood1 = @(params) -sum(log(wblpdf(data1, params1(1), params1(2))));
    neg_log_likelihood2 = @(params) -sum(log(wblpdf(data2, params2(1), params2(2))));
    
    % MLE estimates for separate data
    params1_mle = fminsearch(neg_log_likelihood1, params1);
    params2_mle = fminsearch(neg_log_likelihood2, params2);
    
    % Log-likelihood values
    LL1 = -neg_log_likelihood1(params1_mle);
    LL2 = -neg_log_likelihood2(params2_mle);

    % Compute BIC for both models
    K1 = 2; % Number of parameters for T1 model
    K2 = 2; % Number of parameters for T2 model
    Sx = length(data1);
    Sy = length(data2);
    BIC_LL1 = -2 * (LL1) + K1 * log(Sx);
    BIC_LL2 = -2 * (LL2) + K2 * log(Sy);
    
    % Compute BIC difference
    BIC_diff = exp((abs(BIC_LL2 - BIC_LL1))./2)-1;
end

