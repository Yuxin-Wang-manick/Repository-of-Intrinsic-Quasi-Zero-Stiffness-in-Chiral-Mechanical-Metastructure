% Assuming 'Fr' (frequencies in Hz) and 'Am' (amplitudes in dBm) are loaded

% Signal parameters
Tmax = 0.01; % Time duration in seconds
Fs = 10 * max(Fr); % Sampling frequency, at least 10 times the maximum frequency
t = 0:1/Fs:Tmax; % Time vector

% Initialize the time domain signal
Time_domain_signal = zeros(size(t));

% Impedance for conversion (assumed to be 50 Ohms)
Z = 50;

% Loop through each frequency component
for i = 1:length(Fr)
    % Convert dBm to linear scale (power in milliwatts)
    Power_mW = 10^((Am(i)) / 10); % Convert dBm to milliwatts

    % Convert Power to Voltage (V)
    V = sqrt(Power_mW * Z / 1000); % Voltage in Volts

    % Generate the time-domain signal for this frequency component
    Time_domain_signal = Time_domain_signal + V * cos(2 * pi * Fr(i) * t);
end

% Plot the resulting time-domain signal
figure;
plot(t, Time_domain_signal);
title('Composite Time Domain Signal');
ylim([-0.002 0.002]);
xlabel('Time (s)');
ylabel('Amplitude (V)');
xlim([0 Tmax]);
grid on;
