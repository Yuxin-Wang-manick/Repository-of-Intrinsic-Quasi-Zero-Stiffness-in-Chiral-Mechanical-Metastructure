% % Set display format to show more precision
% format long
% 
% % Parameters
% R = 30e-6;      % Radius of the MEMS circular plate (m)
% h0 = 100e-6;       % Initial gap thickness (m)
% mu = 1.81e-5;    % Viscosity of air (Pa.s)
% omega = 2*pi*1e4; % Resonance frequency (rad/s)
% 
% % Discretization in radial direction
% Nr = 5000;        % Number of grid points in radial direction
% dr = R / (Nr-1); % Radial step size
% 
% % Define radial positions (avoid r=0 to prevent singularity at center)
% r = linspace(dr, R, Nr);  % Radial positions from dr to R
% 
% % Time settings
% T = 1 / omega;    % Period of oscillation
% dt = T / 5000;     % Time step
% time_steps = 5000; % Number of time steps
% 
% % Range of amplitudes (from 0 to 1 micron)
% A0_range = linspace(0, 1e-7, 1000);  % Amplitude from 0 to 1 micron
% damping_coefficients = zeros(size(A0_range));  % Store damping coefficients
% 
% % Loop over amplitude range
% for a_idx = 1:length(A0_range)
%     A0 = A0_range(a_idx);  % Current amplitude
% 
%     % Initialize pressure distribution (small non-zero initial guess)
%     p = ones(Nr,1) * 1e-5;  % Initialize with small non-zero pressure
% 
%     % Loop over time steps to solve Reynolds equation
%     for t = 1:time_steps
%         h = h0 + A0 * sin(omega * t * dt);  % Film thickness variation
% 
%         % Finite difference solution of Reynolds equation
%         for i = 2:Nr-1
%             dpdr = (p(i+1) - p(i-1)) / (2 * dr);    % First derivative in r
%             d2pdr2 = (p(i+1) - 2 * p(i) + p(i-1)) / (dr^2); % Second derivative
% 
%             % Update pressure using Reynolds equation in cylindrical coordinates
%             p(i) = p(i) + dt * ((h^3 / (12 * mu)) * (1/r(i) * dpdr + d2pdr2));
%         end
% 
%         % Apply boundary conditions
%         p(1) = p(2);  % Neumann BC at center (symmetry)
%         p(Nr) = 0;    % Dirichlet BC at the edge (atmospheric pressure)
%     end
% 
%     % Calculate damping force
%     F_damping = 2 * pi * sum(p .* r' * dr);  % Ensure r is transposed to match vector dimensions
% 
%     % Calculate the maximum velocity (peak velocity)
%     v_max = A0 * omega;  % Peak velocity
% 
%     % Calculate the damping coefficient
%     if v_max > 0
%         C_damping = F_damping / v_max;
%     else
%         C_damping = 0;  % Handle case when amplitude is zero
%     end
% 
%     % Store the damping coefficient for this amplitude
%     damping_coefficients(a_idx) = C_damping;
% end
% 
% % Plot the damping coefficient vs vibration amplitude
% figure;
% plot(A0_range * 1e6, damping_coefficients, 'LineWidth', 2);
% xlabel('Vibration Amplitude (microns)');
% ylabel('Damping Coefficient (Ns/m)');
% title('Damping Coefficient vs Vibration Amplitude');
% grid on;
mu = 1.81e-5; % 空气粘度 (Pa·s)
r = 30E-6;     % 圆板半径 (m)
d = 60E-6;     % 间隙 (m)
v = 2.47E-2;      % 圆板移动速度 (m/s)

F = calculate_damping_force(mu, r, d, v);

function F = calculate_damping_force(mu, r, d, v)
    % 计算圆板向平面基底移动时的压膜阻尼力
    %
    % 输入参数：
    %   mu: 流体动力粘度 (Pa·s)
    %   r: 圆板半径 (m)
    %   d: 圆板与基底的间隙 (m)
    %   v: 圆板移动速度 (m/s)
    %
    % 输出参数：
    %   F: 阻尼力 (N)

    % 检查输入参数是否合理
    if d <= 0 || r <= 0 || v <= 0 || mu <= 0
        error('输入参数必须为正数。');
    end

    % 计算间隙与半径的比例 beta = d / r
    beta = d / r;

    % 计算几何修正因子 eta(beta)
    % eta = 1 / (1 + 0.6 * beta + 0.1 * beta^2);

    % 计算阻尼力 F
    F = (3 * pi * mu * r^4 * v ) / (2 * d^3) ;%* eta;

    % 显示结果
    fprintf('阻尼力 F = %.6f N\n', F);
end



