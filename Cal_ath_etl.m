clc;
%计算谐振系统的理论频率响应曲线x_omiga
% x_1 = [0:0.0001:5e-3];
k=0.12;
% k = 1;%4.578e-05.*2.159.*x_1.^1.159;
% k = 1.6334*1E-10*9.8/(0.01713*1E-60);
% m = 2.5862*1E-10;% 1.6334*1E-10kg
m = 2.5862*1E-10;% 1.6334*1E-10kg
w_0 = sqrt(k/m);
w_m =7748.09;%2*pi*681.59;
Q_o=12580.62903;
C_damping=9.99703430596545e-12;%2.57573*1E-10;
B = 8159.34-7771.9;%带宽Hz

Q_m = m*w_m/C_damping;%12580.62903/23.09
Q_m1=m*2*pi*w_m/C_damping;%12580.62903/23.09;%23.09;
Q_m2=79.9;
a_app_omiga = 9.8;



%Q点腔长变化引发的干涉光功率变化
Lamda_m = 1488.4;%干涉峰波长，单位nm
FSR = 11.5;%自由谱宽，单位nm
X = 87928.71;%腔长，单位nm
%delta_L = x_1;%波长变化，单位nm
delta_Lamda = FSR/Lamda_m;%G_lamda/x,腔长x转波长
k_lamda_x = delta_Lamda;
%delta_Lamda，单位nm，delta_Lamda = 0.5*FSR*delta_L/(L*Lamda_m),delta_L是后面的G_iw^-1;
G_vp = 0.53*1E3;%响应因子Peak Conversion Gain, 18.8 x 1E6 V/W;1E3是把W转换成mW
k_p_lamda = 0.0009*1E9;%Q点的功率-波长转换系数，单位W/nm
G_xp = k_lamda_x/k_p_lamda;%功率变化，PW(单位W)
G_xv = G_xp/G_vp;
R_omega=16;%输出阻抗Ω
Gain=30;%增益
G_vi = Gain*R_omega;%电阻×电流
NEP=0.34*1E-12;%等效噪声功率W/√Hz

%相对于光源的损耗率
D_1=2.089;%干涉增益+2.089dB
D_2=-17.055;%光路损耗17.055dB
D_3=-2.481;%
E_e = 1.602*1E-19;%单位 C
v = 673400.6734;% Hz
P = 10*log10(14.85); % dBm
P_a = 0.001*10^((P+D_1+D_2+D_3)/10);% W
R = 0.53;%A/W
K = 2*E_e*(v^2)*P_a*R;

w=0:0.1:100000;
%计算谐振系统的频率响应
G_iw = 1./(w_m^2-w.^2+1j.*(w*w_m/Q_m2));
x_omiga = abs(G_iw)*a_app_omiga;


% hold on
% plot(w,x_omiga,'-r');
% ylabel('x (m)')
% xlabel('Frequency (Hz)')%把纵坐标换成反射率
% hold off


% 计算热噪声Noise from thermal Brownian motion
k_b = 1.380649*1E-23;%J/K
T = 295;%K
ath = sqrt(4*k_b*T*w_m/(m*Q_m2))/9.8;%g/√Hz
%绘制常值函数
Ath = ones(size(w))*1E6*ath;%[1E6*ath 1E6*ath 1E6*ath];%ug/√Hz

%计算射孔噪声 Shot Noise
a_s=G_xv.*G_vi.*Gain*sqrt(K).*abs(G_iw).^(-1);%g/√Hz
A_shot=1E6*a_s;%ug/√Hz

% figure; % Create a new figure
hold on; % Hold on to add multiple plots to the same figure


plot(w,Ath,'-b');
set(gca, 'YScale', 'log')
% ylabel('as (m)')
xlabel('Frequency (Hz)')

plot(w,A_shot,'-r');
set(gca, 'YScale', 'log')
% ylabel('as (m)')
xlabel('Frequency (Hz)')%把纵坐标换成反射率
% hold off;
% grid on; % Add grid to the plot

%计算探测器噪声 Detector Noise
a_NEP=NEP*Gain*G_xp.*abs(G_iw).^(-1);%g/√Hz,
A_NEP1=1E6*a_NEP;%ug/√Hz
% 
% 
% figure; % Create a new figure
hold on; % Hold on to add multiple plots to the same figure

plot(w,A_NEP1,'-g');
set(gca, 'YScale', 'log')

%ylabel('aNEP (m)')
xlabel('Frequency (Hz)')%把纵坐标换成反射率


%总噪声
N_total=sqrt(A_shot.^2+A_NEP1.^2+(1E6*ath)^2);
plot(w,N_total,'-m');
set(gca, 'YScale', 'log')
 xlim([-100 10100]);

hold off;
% grid on; % Add grid to the plot

