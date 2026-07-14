
% Cilia analysis from z-stack frames
% Adjust this path as needed
% Step-1
clc
clear

% Get a list of all .tif files in the specified directory
srcFiles = dir('C:\\*.tif');

% Initialize variables to store results
B00 = [];
B11 = [];
B22 = [];

% Loop through each image file
for i = 1:length(srcFiles)
    % Read the image
    filename = strcat('C:\Users\Address\Desktop\Image\', srcFiles(i).name);
    C = imread(filename);
    
    I = im2double(C);
    % Perform calculations on the image sections and size
    
  
    II=(zeta(1./1000.^1000).*10.^(-1))+(I).^1; % You can chnage the 10.^(-.9) to increase the number of detection 
    % and to reduce the noise around cilia by setting (I).^.8 and set the 10.^(-.9)
    % then the conatsrt is increased for cilia 
     
       
     Yx1 = asin(II).*(exp(II)) + (19.*II.^7)./210 + (II.^6)./9 + (II.^5)./5 + (II.^4)./3 + 2.*(II.^3)./3 + II;

     Yx2 = ((real(asin(Yx1).*(exp(Yx1)))).^20) - (imag(asin(Yx1).*(exp(Yx1))));
    BB = ((real(asin(Yx2).*(exp(Yx2)))).^20) - (imag(asin(Yx2).*(exp(Yx2))).^-2);
    L1 = BB(:,:,2)- 255;
    AA = im2double(imag((log(L1))));
   
    imshow(AA);
    
    % Track the figure number
    fig_num = gcf;
    disp(['Figure number for image ' num2str(i) ': ' num2str(fig_num.Number)]);
      %title(['Processed Image ' num2str(i)]);



  
    % Find relevant values in the section
    [x, y] = find(AA ~= inf & AA ~= -inf & AA ~= 0);
    %[x, y] = find(~isinf(AA) & AA ~= 0);
    b0 = double((log(exp(vpa(x.^2)).*(exp(vpa(y.^2))))));
    b1 = double(vpa(psi(x)).*psi(y));
    b2 = double(psi(sqrt((vpa(x.^2) + vpa(y.^2)))));
    
    % Store the results in arrays
    b0_array{i} = b0;
    b1_array{i} = b1;
    b2_array{i} = b2;
    
    % Concatenate values for final calculations if not the first iteration

     if i > 0
        N2 = length(x);
        B00 = [B00; b0_array{i}(1:N2,1).*b0(1:N2,1).*b1_array{i}(1:N2,1).*b1(1:N2,1).*b2_array{i}(1:N2,1).*b2(1:N2,1)];
        B11 = [B11; b1_array{i}(1:N2,1).*b1(1:N2,1).*b2_array{i}(1:N2,1).*b2(1:N2,1)];
        B22 = [B22; b2_array{i}(1:N2,1).*b2(1:N2,1)];
    end
end


% Final calculations
BT = B11 ./ B22;
F = double(vpa(log(B00 ./ BT)));


% Plot the results
figure;
plot(F);
xlabel('Segmented Cilia Coordinates (x,y) from z-stack images');
%ylabel('Value'); 
title('Plot of F');
ylabel('$F=\ln\left(\frac{\ln\left({\mathrm{e}}^{x^2}\,{\mathrm{e}}^{y^2}\right)\,\psi \left(\sqrt{x^2+y^2}\right)}{\psi \left(x\right)\,\psi \left(y\right)}\right)$', 'Interpreter', 'latex');

grid on;
%%%%%%%%%%%%%

% Calculate mean of FFT of F
T1 = mean(abs(fft(F)));
disp(['T1=Average of FFT  F: ' num2str(T1)]);

X1=sin(F./pi);
T2= mean(abs(fft(X1)));
disp(['T2=Sin of Average of FFT of F: ' num2str(T2)]);

% Step-2
% Write data to an Excel file, at each step of ruiing the code give index of F1 or F2
% xlswrite('C:\Users\Address\Desktop\xlsxFiles\F.xlsx',F)
% disp(['File F saved to: xlsxFiles']);

% Initialize base file path and name
basePath = 'C:\Users\Address\Desktop\xlsxFiles\';
baseFileName = 'F';

% Initialize index
index = 1;

% Construct full file name
fileName = sprintf('%s%d.xlsx', baseFileName, index);
fullFilePath = fullfile(basePath, fileName);

% Loop to find the next available index
while isfile(fullFilePath)
    index = index + 1;
    fileName = sprintf('%s%d.xlsx', baseFileName, index);
    fullFilePath = fullfile(basePath, fileName);
end

% Save the file
xlswrite(fullFilePath, F);

% Display the saved file path
disp(['File F saved to: ', fullFilePath]);


% Step-3
% Read the xlsx files from xlsxFile and do calculation and save as xlsx in
% result and ANOVA check and Automatically selected from one of the groups with higher samples while two groups 
% have been catgorized based on the least varince and least mean and
% genetes the rwowsie mean based on the median of F in which the
% Step-length sampling does generte the whole plot F . 


% Specify the directory containing the Excel files
excelDirectoryPath = 'C:\Users\Address\Desktop\xlsxFiles'; % Adjust this path as needed

% Get a list of all *.xlsx files in the directory
excelFilePattern = fullfile(excelDirectoryPath, '*.xlsx');
xlsxFiles = dir(excelFilePattern);

% Initialize arrays to store the results
fileNames = cell(length(xlsxFiles), 1);
groupData = cell(length(xlsxFiles), 3); % Columns: File, T1i, T2i

% Loop through each Excel file and process its content
for k = 1:length(xlsxFiles)
    % Get the full file name
    baseFileName = xlsxFiles(k).name;
    fullFileName = fullfile(excelDirectoryPath, baseFileName);
    fileNames{k} = baseFileName;

    % Read the data from the Excel file using readtable
    rawData = readtable(fullFileName);

    % Extract relevant data from the raw data (assuming F1i is in the first column)
    Fi = rawData{:, 1};

    % Convert Fi to double (if necessary)
    if iscell(Fi)
        Fi = cell2mat(Fi);
    end
    Fi = double(Fi);

    % Perform calculations
    T1i = mean(abs(fft(Fi)));
    T2i = mean(abs(fft(sin(Fi ./ pi))));

    % Store the results in group data array
    groupData{k, 1} = baseFileName;
    groupData{k, 2} = T1i;
    groupData{k, 3} = T2i;
end

% Prepare data for writing to Excel
headers = {'File', 'T1i', 'T2i'};
output_data = [headers; groupData];

% Write results to an Excel file
outputFileName = 'C:\Users\Address\Desktop\results\results_group1.xlsx';
writecell(output_data, outputFileName, 'Sheet', 'Sheet1');

disp(['Results saved to ' outputFileName]);

% Loop through each Excel file and read its content
dataCells = cell(length(xlsxFiles), 1);
for k = 1:length(xlsxFiles)
    % Get the full file name
    baseFileName = xlsxFiles(k).name;
    fullFileName = fullfile(excelDirectoryPath, baseFileName);

    % Read the data from the Excel file using readtable
    rawData = readtable(fullFileName);

    % Convert raw data to double, assuming the data of interest is in the first column
    F = rawData{:, 1};
    dataCells{k} = F;
end

% Find the maximum length of data
maxLength = max(cellfun(@length, dataCells));

% Initialize matrix F with NaNs
F = nan(maxLength, length(xlsxFiles));

% Fill matrix F with data from each file
for k = 1:length(xlsxFiles)
    dataLength = length(dataCells{k});
    F(1:dataLength, k) = dataCells{k};
end

outputFileName = 'C:\Users\Address\Desktop\results\F.xlsx';
writematrix(F, outputFileName, 'Sheet', 'Sheet1');

% Load F from the base workspace
F = evalin('base', 'F'); % Load F from the base workspace

% Get the number of groups and the number of observations per group
[numObservations, numGroups] = size(F);

% Convert the data to a single vector
data = F(:);

% Create the group labels
group = repmat(reshape(1:numGroups, 1, []), numObservations, 1);
group = group(:);
group = arrayfun(@(x) ['Group ', num2str(x)], group, 'UniformOutput', false);

% Performing ANOVA
[p, tbl, stats] = anova1(data, group);

% Display the p-value
disp(['p-value: ', num2str(p)]);

% Create a boxplot to visualize intergroup variation
figure;
boxplot(data, group);
title('Boxplot of Groups');
ylabel('Values');
xlabel('Groups');

% Add ANOVA results as text on the plot
text(1.5, max(data)-1, ['p-value: ', num2str(p)], 'FontSize', 12, 'Color', 'red');

% If the ANOVA results are significant, perform post-hoc test
if p < 0.05
    % Perform Tukey's Honestly Significant Difference (HSD) test
    [c, m, h, gnames] = multcompare(stats);

    % Plot the results of the post-hoc test
    figure;
    multcompare(stats);
    title('Post-hoc Multiple Comparison');
end

% Identify the group with the least variance and mean difference
groupVariances = var(F, 0, 1, 'omitnan');
groupMeans = mean(F, 1, 'omitnan');
[~, minVarGroup] = min(groupVariances);
[~, minMeanDiffGroup] = min(abs(groupMeans - mean(groupMeans)));

% Determine the group with the higher number of samples
sampleCounts = sum(~isnan(F), 1);
[~, maxSampleGroup] = max(sampleCounts);

% Randomly generate a plot from the group with the higher number of samples
figure;
plot(F(:, maxSampleGroup));
title(['Random Plot from Group ', num2str(maxSampleGroup)]);
xlabel('Sample Index');
ylabel('Value');

% Additional plot with median column size and step-length
medianColSize = round(median(sum(~isnan(F), 1)));

% Calculate SL such that the number of row-wise mean samples equals the median column size
SL = ceil(numObservations / medianColSize);

% Calculate the row-wise mean with step-length SL
rowMeans = nan(medianColSize, 1);
rowIndex = 1;
for i = 1:SL:numObservations
    rowEnd = min(i + SL - 1, numObservations);
    rowMeans(rowIndex) = mean(F(i:rowEnd, :), 'all', 'omitnan');
    rowIndex = rowIndex + 1;
    if rowIndex > medianColSize
        break;
    end
end

% Trim the rowMeans to the median column size
rowMeans = rowMeans(1:medianColSize);

% Plot the row-wise mean
figure;
plot(rowMeans);
title('Row-wise Mean with Step-Length');
xlabel('Step Index');
ylabel('Mean Value');


