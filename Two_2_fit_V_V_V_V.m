% Specify the directory where the CSV files are located
folderPath = 'E:\01.Micronano3Dpendulumn\00.Data\20240716\2fit';

% Specify the folder where the .xlsx files will be saved
saveFolderPath = 'E:\01.Micronano3Dpendulumn\00.Data\20240716\数据计算\PeakGroup_mV';

% Ensure the save folder exists, if not, create it
if ~exist(saveFolderPath, 'dir')
    mkdir(saveFolderPath);
end

% Specify the full file path for the .xlsx file where all groups' data will be saved
excelFileName = fullfile(saveFolderPath, 'PeakGroups_mV.xlsx');

% Total number of files
totalFiles = 500;

% Number of files per group
groupSize = 5;

% Impedance of the measurement system
R = 50; % in ohms

% Preallocate arrays to store the linear fit coefficients, R-squared values, and the result at x=1
linearCoefficients = zeros(totalFiles/groupSize, 2); % Each row will store the coefficients [slope, intercept]
R_squared = zeros(totalFiles/groupSize, 1); % Store the R-squared values
resultAtX1 = zeros(totalFiles/groupSize, 1); % Stores the result of the linear fit when x=1

% Preallocate a matrix to store all peak voltage data in columns
peakVoltageData = zeros(groupSize, totalFiles/groupSize);

% Track the proportion of R-squared < 0.97
lowRSquareCount = 0;

% Loop through the files in groups of 5
for groupIdx = 0:(totalFiles/groupSize - 1)
    
    % Initialize arrays to store peak values (Y) and the corresponding Acc vectors (X)
    peakVoltage_mV = zeros(groupSize, 1);
    
    for k = 1:groupSize
        % Determine the file number and the corresponding file name
        fileNum = groupIdx * groupSize + (k - 1);
        fileName = sprintf('Trace_%04d.csv', fileNum);
        fullFileName = fullfile(folderPath, fileName);
        fprintf('Now reading %s\n', fullFileName);
        
        % Check if the file exists before reading
        if isfile(fullFileName)
            % Read the CSV file into a table
            dataTable = readtable(fullFileName);
            
            % Extract the columns starting from row 31 (to skip the first 30 rows)
            frequencyVector = dataTable{31:end, 1};
            powerVector_dBm = dataTable{31:end, 2};  % Power in dBm
            
            % Remove non-finite values (NaN, Inf) from the data
            validIndices = isfinite(frequencyVector) & isfinite(powerVector_dBm);
            frequencyVector = frequencyVector(validIndices);
            powerVector_dBm = powerVector_dBm(validIndices);
            
            % Identify the peak value at the center frequency (in dBm)
            [peakPower_dBm, ~] = max(powerVector_dBm);
            
            % Convert peak power (in dBm) to voltage (in mV) using R = 50 ohms
            peakPower_W = 10^(peakPower_dBm / 10) / 1000;  % Convert dBm to watts
            peakVoltage_mV(k) = sqrt(peakPower_W * R) * 1000; % Convert watts to voltage in mV
        else
            warning('File %s does not exist.', fullFileName);
        end
    end
    
    % Store the peak voltage values in the matrix
    peakVoltageData(:, groupIdx+1) = peakVoltage_mV;
    
    % Retrieve the corresponding Acc vector from the workspace for this group
    AccName = sprintf('Acc_%04d', groupIdx);
    Acc = evalin('base', AccName);
    
    % Perform linear fit (degree 1) for the current group with the corresponding Acc vector
    [p, S] = polyfit(Acc, peakVoltage_mV, 1); % Fit a linear polynomial and store the structure for R-squared
    
    % Store the linear fit coefficients in the array
    linearCoefficients(groupIdx+1, :) = p;
    
    % Calculate the R-squared value
    R_squared(groupIdx+1) = 1 - (S.normr / norm(peakVoltage_mV - mean(peakVoltage_mV)))^2;
    
    % Check if the R-squared value is less than 0.97
    if R_squared(groupIdx+1) < 0.97
        lowRSquareCount = lowRSquareCount + 1;
    end
    
    % Calculate the value of the linear fit at x = 1
    resultAtX1(groupIdx+1) = polyval(p, 1);
end

% Create a table with the column names prefixed by 'Group_'
columnNames = arrayfun(@(i) sprintf('Group_%04d', i), 0:(totalFiles/groupSize - 1), 'UniformOutput', false);
peakVoltageTable = array2table(peakVoltageData, 'VariableNames', columnNames);

% Write the peak voltage data to the same sheet in an Excel file
writetable(peakVoltageTable, excelFileName, 'Sheet', 'PeakVoltage_mV');

% Output the linear fit coefficients, R_squared, and resultAtX1 to the MATLAB workspace
assignin('base', 'linearCoefficients', linearCoefficients);
assignin('base', 'R_squared', R_squared);
assignin('base', 'JIE', resultAtX1);

% Display a message indicating completion and R-squared analysis
disp('Linear fit complete.');
disp('The linear fit coefficients, R-squared values, and result at x=1 are stored in ''linearCoefficients'', ''R_squared'', and ''JIE'' respectively.');
fprintf('Proportion of R-squared values less than 0.97: %.2f%%\n', (lowRSquareCount / (totalFiles/groupSize)) * 100);
