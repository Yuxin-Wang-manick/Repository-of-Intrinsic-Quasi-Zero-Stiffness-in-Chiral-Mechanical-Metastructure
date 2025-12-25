% Define the parameters

% Generate x values from 0 to 10 with a step size of 0.1
x = 0:0.1:10;

% Define the function f(x) as per the given formula
f_x = a1 * exp(-(b1) * (x - c1).^2) + ...
      a2 * exp(-((x - b2)/c2).^2) + ...
      a3 * exp(-((x - b3)/c3).^2);

% Convert the values from dB to magnification
magnification = 10.^(f_x / 20);

% Output as a column vector in the workspace
magnification_column_vector = magnification(:);

% Display the result in the workspace
assignin('base', 'magnification_column_vector', magnification_column_vector);

% Optionally, display in the command window
disp('The magnification column vector has been saved to the workspace.');
