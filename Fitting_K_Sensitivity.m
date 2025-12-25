% Initialize array to store the slopes of the fitted lines
slopes = zeros(100, 1);

% Loop through each set of column vectors
for i = 0:99
    % Generate the names for 'Acc_' and 'Group_' vectors with the correct suffix
    Acc_name = sprintf('Acc_%04d', i);
    Group_name = sprintf('Group_%04d', i);
    
    % Extract the data for X and Y from the workspace
    X = eval(Acc_name);   % X values (Acc_)
    Y = eval(Group_name); % Y values (Group_)
    
    % Perform linear fit
    p = polyfit(X, Y, 1); % First-degree polynomial fit (linear)
    
    % Store the slope (the first coefficient in p)
    slopes(i+1) = p(1);
end

% Save the slopes to an Excel file
filename = 'E:\01.Micronano3Dpendulumn\00.Data\20240716\数据计算\PeakGroup_mV\slopes.xlsx';
xlswrite(filename, slopes, 'Slopes', 'A1');

disp('Slopes have been successfully saved to the Excel file.');
