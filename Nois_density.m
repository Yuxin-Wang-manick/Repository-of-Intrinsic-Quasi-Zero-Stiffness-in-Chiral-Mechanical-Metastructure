% Assuming Frq and Noi are already in the workspace

% Define the limits for integration
lower_limit = 400;
upper_limit = 10000;

% Find indices corresponding to the integration limits
idx_start = find(Frq >= lower_limit, 1);
idx_end = find(Frq <= upper_limit, 1, 'last');

% Extend the Frq and Noi arrays to include the boundaries at 400 Hz and 10000 Hz
Frq_extended = [lower_limit; Frq(idx_start:idx_end); upper_limit];
Noi_extended = [0; Noi(idx_start:idx_end); 0];

% Calculate the area under the curve using the trapezoidal rule
area_value = trapz(Frq_extended, Noi_extended);

% Display the result with correct units
fprintf('The area of the enclosed region between 400 Hz and 10,000 Hz is: %.10f mW·Hz\n', area_value);

% Plot the original data points, connected lines, and vertical boundary lines
figure;
hold on;
plot(Frq, Noi, 'bo-', 'MarkerFaceColor', 'b'); % Original data points connected
plot([lower_limit, upper_limit], [0, 0], 'k-', 'LineWidth', 1); % X-axis

% Plot vertical lines at the integration limits
line([lower_limit, lower_limit], [0, interp1(Frq, Noi, lower_limit)], 'Color', 'g', 'LineStyle', '--', 'LineWidth', 2);
line([upper_limit, upper_limit], [0, interp1(Frq, Noi, upper_limit)], 'Color', 'g', 'LineStyle', '--', 'LineWidth', 2);

% Highlight the enclosed area
fill(Frq_extended, Noi_extended, 'cyan', 'FaceAlpha', 0.3, 'EdgeColor', 'none');

title('Connected Data Points with Enclosed Area');
xlabel('Frequency (Hz)');
ylabel('Amplitude (mW)');
legend('Data Points', 'Boundary Lines', 'Enclosed Area');
grid on;
hold off;
