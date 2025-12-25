clc;
%计算谐振系统的理论频率响应曲线x_omiga
% x_1 = [0:0.0001:5e-3];
k = 1;%4.578e-05.*2.159.*x_1.^1.159;
m = 1.11101795*1E-10;% 1.6334*1E-10kg
w_0 = sqrt(k/m);
w_m =7748.09;%2*pi*681.59;
Q_o=12580.62903;
C_damping=2.57573*1E-10;
Q_m = m*w_m/C_damping;%12580.62903/23.09
Q_m1=20000;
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

k_lamda_x1 = delta_Lamda*1E9;%m
%delta_Lamda，单位nm，delta_Lamda = 0.5*FSR*delta_L/(L*Lamda_m),delta_L是后面的G_iw^-1;
k_p_lamda1 = 0.0009*1E12;%Q点的功率-波长转换系数，单位mW/m

G_px = k_p_lamda1/k_lamda_x1;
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

w=0:0.1:10000;
%计算谐振系统的频率响应
G_iw = 1./(w_m^2-w.^2+1j.*(w*w_m/Q_m1));
x_omiga = abs(G_iw)*a_app_omiga;

% 计算热噪声Noise from thermal Brownian motion
k_b = 1.380649*1E-23;%J/K
T = 295;%K
ath = sqrt(4*k_b*T*w_m/(m*Q_m1));%g/√Hz
%绘制常值函数
Ath = ones(size(w))*1E6*ath;%[1E6*ath 1E6*ath 1E6*ath];%ug/√Hz

%计算射孔噪声 Shot Noise
a_s=G_xv.*G_vi.*Gain*sqrt(K).*abs(G_iw).^(-1);%g/√Hz
A_shot=1E6*a_s;%ug/√Hzt

%计算探测器噪声 Detector Noise
a_NEP=NEP*Gain*G_xp.*abs(G_iw).^(-1);%g/√Hz,
A_NEP1=1E6*a_NEP;%ug/√Hz
%总噪声
N_total=sqrt(A_shot.^2+A_NEP1.^2+(1E6*ath)^2);

%%理论灵敏度
Sim_a_o = (G_px*1E-3.*x_omiga*R*Gain).^2*R_omega*1E3;%需要加上损耗，再转换成毫瓦，这里算的是1g下的也就是mW/g,这里W和mW的转换需要细心

Sim_a1 = 10.*log10(Sim_a_o);
Sim_a2 = 10.^((Sim_a1+D_1+D_2+D_3)/10);

%%理论噪声谱密度
sim_V = sqrt(Sim_a2*1E-3*50);%单位V/g,50是阻抗
sim_VHz1 = sim_V.*N_total*1E-6;%单位V/√Hz
sim_VHz2 = sim_V.*Ath*1E-6;%单位V/√Hz
sim_VHz3 = sim_V.*A_shot*1E-6;%单位V/√Hz
sim_VHz4 = sim_V.*A_NEP1*1E-6;%单位V/√Hz

sim_PSDW1 = sim_VHz1.^2;%单位W/Hz
sim_PSDW2 = sim_VHz2.^2;%单位W/Hz
sim_PSDW3 = sim_VHz3.^2;%单位W/Hz
sim_PSDW4 = sim_VHz4.^2;%单位W/Hz


sim_PSD_dBm1 = 10.*log10(sim_PSDW1*1E3);%单位dBm/Hz
sim_PSD_dBm2 = 10.*log10(sim_PSDW2*1E3);%单位dBm/Hz
sim_PSD_dBm3 = 10.*log10(sim_PSDW3*1E3);%单位dBm/Hz
sim_PSD_dBm4 = 10.*log10(sim_PSDW4*1E3);%单位dBm/Hz

%%绘图
hold on
plot(w,sim_PSD_dBm1,'-r');
plot(w,sim_PSD_dBm2,'-r');
plot(w,sim_PSD_dBm3,'-r');
plot(w,sim_PSD_dBm4,'-r');
% ylabel('Simu_a_sensitivity (mW/g)');
% xlabel('Frequency (Hz)');%把纵坐标换成反射率
hold off







