clc;
%计算谐振系统的理论频率响应曲线x_omiga
% x_1 = [0:0.0001:5e-3];
k = 1;%4.578e-05.*2.159.*x_1.^1.159;
m = 1.6334*1E-10;% 1.6334*1E-10kg 2.5862*1E-10
w_0 = sqrt(k/m);
w_m =7748.09;%2*pi*681.59;
Q_o=12580.62903;
C_damping=2.57573*1E-10;
Q_m = m*w_m/C_damping;%12580.62903/23.09
Q_m1=23.09;
a_app_omiga =9.8; %1.83*1E-9;%mW/g
w=[0 50 10000];


%Q点腔长变化引发的干涉光功率变化
Lamda_m = 1488.4;%干涉峰波长，单位nm
FSR = 11.5;%自由谱宽，单位nm
X = 87928.71;%腔长，单位nm
%delta_L = x_1;%波长变化，单位nm
delta_Lamda = FSR/Lamda_m;%G_lamda/x,腔长x转波长,nm
k_lamda_x = delta_Lamda*1E9;%m
%delta_Lamda，单位nm，delta_Lamda = 0.5*FSR*delta_L/(L*Lamda_m),delta_L是后面的G_iw^-1;
G_vp = 0.53*1E3;%响应因子Peak Conversion Gain, 18.8 x 1E6 V/W
k_p_lamda = 0.0009*1E12;%Q点的功率-波长转换系数，单位mW/m
G_px = k_p_lamda/k_lamda_x;%功率变化，PW(单位W)
R_omega=16;%输出阻抗Ω
Gain=30;%增益
G_vi = Gain*R_omega;%电阻×电流

%相对于光源的损耗率
D_1=2.089;%干涉增益+2.089dB
D_2=-17.055;%光路损耗17.055dB
D_3=-2.481;%
R = 0.53;%A/W


w=0:0.1:10000;
%计算谐振系统的频率响应
G_iw = 1./(w_m^2-w.^2+1j.*(w*w_m/Q_m1));
x_omiga = abs(G_iw)*a_app_omiga;


Simu_a_o = (G_px*1E-3.*x_omiga*R*Gain).^2*R_omega*1E3;%需要加上损耗，再转换成毫瓦，这里算的是1g下的也就是mW/g,这里W和mW的转换需要细心

Simu_a1 = 10.*log10(Simu_a_o);
Simu_a2 = 10.^((Simu_a1+D_1+D_2+D_3)/10);

hold on
plot(w,Simu_a2,'-r');
% ylabel('Simu_a_sensitivity (mW/g)');
% xlabel('Frequency (Hz)');%把纵坐标换成反射率
hold off

