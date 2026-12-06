%% Inicializacao dos parametros

%% 1. Potencia e barramento
Vdc0   = 400;        % tensao nominal do barramento 
R      = 20;         % carga nominal 
Cdc    = 1e-3;       % capacitor do barramento 
R_step = 16;         % carga apos o degrau 
t_step = 0.1;        % instante do degrau de carga 
R2     = R*R_step/(R - R_step);   % resistor ligado em paralelo no degrau 

%% 2. Fontes e ultracapacitor
Vb     = 200;        % bateria 1a vida 
Vpv    = 250;        % bateria 2a vida 
Vc0    = 300;        % tensao inicial do ultracapacitor 
C      = 0.1;        % capacitancia do ultracapacitor 

%% 3. Indutores (projeto para 10 % de ondulacao)
Lb     = 3.4e-3;     
Lpv    = 6.0e-3;     
Lc     = 3.8e-3;    

%% 4. Chaveamento e passos de simulacao
fs     = 20e3;       % frequencia de comutacao [Hz]
Ts_pwm = 1/fs;       % periodo da portadora [s]
Ts     = 1e-6;       % passo do controle [s]
Ts_sim = Ts/15;      % passo do powergui, do PWM e das etapas 2 e 3 [s]
dmin   = 0.02;       % limites das razoes ciclicas (saida dos PI)
dmax   = 0.98;

%% 5. Condicoes iniciais
% Ordem: [ib; ic; ipv; vdc; vc]
x0_etapas = [0; 0; 0; Vdc0; Vc0];

%% 6. Malha interna: PI de corrente (somado ao feedforward d_ff = 1 - V_k/vdc)

wni  = 2*pi*1000; 
zeta = 0.707;
Kp_b  = 2*zeta*wni*Lb /Vdc0;  
Ki_b  = wni^2*Lb /Vdc0;   
Kp_pv = 2*zeta*wni*Lpv/Vdc0;  
Ki_pv = wni^2*Lpv/Vdc0;  
Kp_c  = 2*zeta*wni*Lc /Vdc0; 
Ki_c  = wni^2*Lc /Vdc0;  
lim_int = 1;         % saida de cada PI limitada em +-1 (anti-windup);
                    

%% 7. Malha externa: droop  i*_k = (V0_k - vdc)/r_k

V0b  = 420;     % bateria 1a vida
rb  = 1.00;     
V0pv = 420;     % bateria 2a vida
rpv = 1.25;     
V0c  = 400;     % ultracapacitor
rc  = 1.00;     

%% 8. Valores esperados (para conferencia)
% Regime: Vb*ib + Vpv*ipv + vc*ic = vdc^2/R, com i_k = (V0_k - vdc)/r_k
g = [Vb/rb, Vpv/rpv, Vc0/rc];  
V0 = [V0b, V0pv, V0c];
Vdc_pre = sum(g.*V0)/(sum(g) + Vdc0/R);            
Vdc_pos = fzero(@(v) sum(g.*(V0 - v)) - v^2/R_step, 400);   
I_pos   = ([V0b V0c V0pv] - Vdc_pos)./[rb rc rpv];  
clear g V0
