%% init_P2026_droop.m
% Inicializacao do modelo P2026_completo_droop.slx (chamado pelos callbacks
% PreLoadFcn e InitFcn do modelo). Controle reduzido ao pedido no item (e)
% do enunciado: PI na corrente de cada indutor + droop na tensao do
% capacitor de saida, com feedforward da razao ciclica de regime.

%% 1. Potencia e barramento
Vdc0   = 400;        % tensao nominal do barramento [V]
R      = 20;         % carga nominal [ohm]  (P = 8 kW)
Cdc    = 1e-3;       % capacitor do barramento [F]
R_step = 16;         % carga apos o degrau [ohm]
t_step = 0.1;        % instante do degrau de carga [s]
R2     = R*R_step/(R - R_step);   % resistor ligado em paralelo no degrau (80 ohm)

%% 2. Fontes e ultracapacitor
Vb     = 200;        % bateria 1a vida [V]
Vpv    = 250;        % bateria 2a vida [V]
Vc0    = 300;        % tensao inicial do ultracapacitor [V]
C      = 0.1;        % capacitancia do ultracapacitor [F]

%% 3. Indutores (projeto para 10 % de ondulacao)
Lb     = 3.4e-3;     % [H]
Lpv    = 6.0e-3;     % [H]
Lc     = 3.8e-3;     % [H]

%% 4. Chaveamento e passos de simulacao
fs     = 20e3;       % frequencia de comutacao [Hz]
Ts_pwm = 1/fs;       % periodo da portadora [s]
Ts     = 1e-6;       % passo do controle [s]
Ts_sim = Ts/15;      % passo do powergui, do PWM e das etapas 2 e 3 [s]
dmin   = 0.02;       % limites das razoes ciclicas (saida dos PI)
dmax   = 0.98;

%% 5. Condicoes iniciais
% Indutores descarregados; Cdc em 400 V e ultracapacitor em 300 V.
% Ordem: [ib; ic; ipv; vdc; vc]
x0_etapas = [0; 0; 0; Vdc0; Vc0];

%% 6. Malha interna: PI de corrente (somado ao feedforward d_ff = 1 - V_k/vdc)
% Planta (com feedforward): L_k s i_k = Vdc d_k  ->  i_k/d_k = Vdc/(L_k s)
% Malha fechada: s^2 + (Kp Vdc/L) s + Ki Vdc/L = s^2 + 2 zeta wni s + wni^2
wni  = 2*pi*1000;    zeta = 0.707;
Kp_b  = 2*zeta*wni*Lb /Vdc0;   Ki_b  = wni^2*Lb /Vdc0;   % 0,07552 / 335,57
Kp_pv = 2*zeta*wni*Lpv/Vdc0;   Ki_pv = wni^2*Lpv/Vdc0;   % 0,13327 / 592,18
Kp_c  = 2*zeta*wni*Lc /Vdc0;   Ki_c  = wni^2*Lc /Vdc0;   % 0,08440 / 375,05
lim_int = 1;         % saida de cada PI limitada em +-1 (anti-windup por clamping);
                     % a soma PI + d_ff e' limitada depois em [dmin, dmax]

%% 7. Malha externa: droop  i*_k = (V0_k - vdc)/r_k
% (valores tambem escritos no bloco MATLAB Function "droop")
V0b  = 420;  rb  = 1.00;     % bateria 1a vida: 20 A em 400 V
V0pv = 420;  rpv = 1.25;     % bateria 2a vida: 16 A em 400 V
V0c  = 400;  rc  = 1.00;     % ultracapacitor:   0 A em 400 V

%% 8. Valores esperados (para conferencia)
% Regime: Vb*ib + Vpv*ipv + vc*ic = vdc^2/R, com i_k = (V0_k - vdc)/r_k
g = [Vb/rb, Vpv/rpv, Vc0/rc];  V0 = [V0b, V0pv, V0c];
Vdc_pre = sum(g.*V0)/(sum(g) + Vdc0/R);            % 400,00 V antes do degrau
Vdc_pos = fzero(@(v) sum(g.*(V0 - v)) - v^2/R_step, 400);   % 397,33 V apos o degrau
I_pos   = ([V0b V0c V0pv] - Vdc_pos)./[rb rc rpv];  % [ib ic ipv] = [22,67 2,67 18,13] A
clear g V0
