% Specify the directory where the CSV files are located
folderPath = 'E:\01.Micronano3Dpendulumn\00.Data\20240716\2fit';

% Total number of files
totalFiles = 500;

% Number of files per group
groupSize = 5;

% Preallocate arrays to store the linear fit coefficients and the result at x=1
linearCoefficients = zeros(totalFiles/groupSize, 2); % Each row will store the coefficients [slope, intercept]
resultAtX1 = zeros(totalFiles/groupSize, 1); % Stores the result of the linear fit when x=1

% Loop through the files in groups of 5
for groupIdx = 0:(totalFiles/groupSize - 1)
    
    % Initialize arrays to store peak values (Y) and the corresponding Acc vectors (X)
    peakValues_dBm = zeros(groupSize, 1);
    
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
            powerVector_dBm = dataTable{31:end, 2};  % Power remains in dBm
            
            % Remove non-finite values (NaN, Inf) from the data
            validIndices = isfinite(frequencyVector) & isfinite(powerVector_dBm);
            frequencyVector = frequencyVector(validIndices);
            powerVector_dBm = powerVector_dBm(validIndices);
            
            % Identify the peak value at the center frequency
            [peakPower_dBm, ~] = max(powerVector_dBm);
            peakValues_dBm(k) = peakPower_dBm;
        else
            warning('File %s does not exist.', fullFileName);
        end
    end
    
    % Retrieve the corresponding Acc vector from the workspace for this group
    AccName = sprintf('Acc%d', groupIdx);
    Acc = evalin('base', AccName);
    
    % Perform linear fit (degree 1)
    p = polyfit(Acc, peakValues_dBm, 1); % Fit a linear polynomial
    
    % Store the linear fit coefficients in the array
    linearCoefficients(groupIdx+1, :) = p;
    
    % Calculate the value of the linear fit at x = 1
    resultAtX1(groupIdx+1) = polyval(p, 1);
end

% Output the linear fit coefficients and resultAtX1 to the MATLAB workspace
assignin('base', 'linearCoefficients', linearCoefficients);
assignin('base', 'JIE', resultAtX1);

% Display a message indicating completion
disp('Linear fit complete.');
disp('The linear fit coefficients and result at x=1 are stored in ''linearCoefficients'' and ''500JIE'' respectively.');
