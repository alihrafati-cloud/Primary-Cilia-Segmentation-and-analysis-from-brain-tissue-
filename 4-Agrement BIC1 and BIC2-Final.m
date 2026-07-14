clc;
clear;

% Set the fixed sample size and number of iterations
sample_size = 30;
num_iterations = 100; % Number of iterations to generate BIC differences

% Initialize results table
results = table('Size', [num_iterations, 3], ...
                'VariableTypes', {'double', 'double', 'double'}, ...
                'VariableNames', {'Iteration', 'BIC_Diff_MC1', 'BIC_Diff_MC2'});

% Loop to generate multiple BIC differences for the fixed sample size
for idx = 1:num_iterations
    % Generate random samples
    [Sample1, Sample2] = generate_random_samples(sample_size);

    % Compute BIC differences
    [BIC_diff_MC1, ~, ~] = compute_bic_difference_MC1(Sample1, Sample2);
    [BIC_diff_MC2, ~, ~] = compute_bic_difference_MC2(Sample1, Sample2);

    % Store BIC differences
    results.Iteration(idx) = idx;
    results.BIC_Diff_MC1(idx) = BIC_diff_MC1;
    results.BIC_Diff_MC2(idx) = BIC_diff_MC2;
end

% Specify the directory path and file name
excelDirectoryPath = 'C:\Users\Address\Desktop';
excelFileName = fullfile(excelDirectoryPath, 'BIC_Differences.xlsx');

% Save results to Excel
writetable(results, excelFileName);

% Display results
disp(results);

% Calculate categories based on BIC values
substantial_BIC1 = results.BIC_Diff_MC1 >= 10 | isinf(results.BIC_Diff_MC1);
substantial_BIC2 = results.BIC_Diff_MC2 >= 10 | isinf(results.BIC_Diff_MC2);
non_substantial_BIC1 = ~substantial_BIC1;
non_substantial_BIC2 = ~substantial_BIC2;

% Count categories
significant_significant = sum(substantial_BIC1 & substantial_BIC2);
significant_non_significant = sum(substantial_BIC1 & non_substantial_BIC2);
non_significant_significant = sum(non_substantial_BIC1 & substantial_BIC2);
non_significant_non_significant = sum(non_substantial_BIC1 & non_substantial_BIC2);

% Create a 2x2 contingency table
table_BIC = [significant_significant, significant_non_significant;
             non_significant_significant, non_significant_non_significant];

% Plot results in a 2x2 table
figure;
h = heatmap({'Significant', 'Non-Significant'}, {'Significant', 'Non-Significant'}, table_BIC);
title('BIC Agreement Comparison');
xlabel('BIC2 Classification');
ylabel('BIC1 Classification');
h.ColorbarVisible = 'off';

% Display kappa coefficient for BIC agreements
kappa_BIC = compute_kappa(substantial_BIC1, substantial_BIC2);
disp(['Kappa for BIC Agreement: ', num2str(kappa_BIC)]);

% Perform chi-square test for agreement
[chi2_stat, p_value] = compute_chi_square_agreement(substantial_BIC1, substantial_BIC2);
disp(['Chi-square p-value for BIC Agreement: ', num2str(p_value)]);

% Function to generate random samples from Weibull distributions
function [Sample1, Sample2] = generate_random_samples(sample_size)
    shape1 = 1 + 2 * rand();
    scale1 = 1 + 2 * rand();
    shape2 = 1 + 2 * rand();
    scale2 = 1 + 2 * rand();
    Sample1 = wblrnd(scale1, shape1, sample_size, 1);
    Sample2 = wblrnd(scale2, shape2, sample_size, 1);
end

% Function to compute kappa coefficient using observed and expected frequencies
function kappa = compute_kappa(data1, data2)
    C = confusionmat(data1, data2);
    N = sum(C(:));
    p0 = sum(diag(C)) / N;
    pe = sum(sum(C, 1) .* sum(C, 2)) / (N * N);
    kappa = (p0 - pe) / (1 - pe);
end

% Function to compute chi-square agreement test
function [chi2_stat, p_value] = compute_chi_square_agreement(data1, data2)
    C = confusionmat(data1, data2);
    total_sum = sum(C(:));
    expected = (sum(C, 2) * sum(C, 1)) / total_sum; % Expected frequencies
    chi2_stat = sum((C(:) - expected(:)).^2 ./ expected(:));
    df = (size(C, 1) - 1) * (size(C, 2) - 1); % Degrees of freedom
    p_value = 1 - chi2cdf(chi2_stat, df);
end

% Function to perform Weibull analysis on two samples (from main code 1)
function [T, params_x, params_y] = analyze_samples(x, y)
    x = sort(x);
    y = sort(y);
    [params_x, ~] = wblfit(x);
    [params_y, ~] = wblfit(y);
    n = length(x);
    WL = wbllike(params_x, x) / wbllike(params_y, y);
    S = sum(log(abs(x ./ y)));
    WCDF = sum(arrayfun(@(xi, yi) wblcdf(xi, params_x(1), params_x(2)) / wblcdf(yi, params_y(1), params_y(2)), x, y));
    %T = abs(((WL).* n) - ((S.^log(n))) / log(((WCDF))));
    T = abs((log(WL).* n) - ((S.^log(n))) / log(((WCDF)./n)));
end

% Function to compute BIC difference using main code 1 approach: T
function [BIC_diff1, BIC_T1, BIC_T2] = compute_bic_difference_MC1(data1, data2)
    [T1, ~, ~] = analyze_samples(data1, data2);
    [T2, ~, ~] = analyze_samples(data2, data1);
    n_T1 = length(data1);
    n_T2 = length(data2);
    BIC_T1 = -2 * (T1) + 2 * log(n_T1);
    BIC_T2 = -2 * (T2) + 2 * log(n_T2);
    BIC_diff1 = exp((abs(BIC_T2 - BIC_T1)) / 2) -1;
end

% Function to compute BIC difference using main code 2 approach: MLE
function [BIC_diff2, BIC_LL1, BIC_LL2] = compute_bic_difference_MC2(data1, data2)
    [params1, ~] = wblfit(data1);
    [params2, ~] = wblfit(data2);
    neg_log_likelihood1 = @(params) -sum(log(wblpdf(data1, params(1), params(2))));
    neg_log_likelihood2 = @(params) -sum(log(wblpdf(data2, params(1), params(2))));
    params1_mle = fminsearch(neg_log_likelihood1, params1);
    params2_mle = fminsearch(neg_log_likelihood2, params2);
    LL1 = -neg_log_likelihood1(params1_mle);
    LL2 = -neg_log_likelihood2(params2_mle);
    K1 = 2;
    K2 = 2;
    Sx = length(data1);
    Sy = length(data2);
    BIC_LL1 = -2 * (LL1) + K1 * log(Sx);
    BIC_LL2 = -2 * (LL2) + K2 * log(Sy);
    BIC_diff2 = exp((abs(BIC_LL2 - BIC_LL1)) / 2) - 1;
end
