function r = impedancia_P2026
% IMPEDANCIA_P2026  Impedancia/admitancia vista pela carga e autovalores,
% com razoes ciclicas fixas (malha aberta) e com PI + droop (malha fechada).
%
% Malha aberta (5 estados): x = [ib ic ipv vdc vc], matriz A(d0) de (15).
% Malha fechada (8 estados): x = [ib ic ipv vdc vc xi_b xi_c xi_pv], com
% A_cl montada pelos blocos A11, A12 e A21 da Secao V-C.
% Em ambos os casos, Z(s) = -Cv (sI - A)^-1 Bl, com Bl = -1/Cdc na linha
% de vdc (corrente incremental extraida do barramento).
%
% Saida r: autovalores, frequencia natural e amortecimento, |Z| nas
% frequencias da Tabela IX e a resposta em frequencia (r.f, r.Zab, r.Zcl).
% Tambem desenha o modulo/fase de Z (Figura 11) e o mapa de autovalores
% (Figura 12).

evalin('base', 'init_P2026_droop');
P = @(nome) evalin('base', nome);
Vb = P('Vb');  Vpv = P('Vpv');  Vc = P('Vc0');  Vdc = P('Vdc0');  R = P('R');
L  = [P('Lb') P('Lc') P('Lpv')];  Cdc = P('Cdc');  C = P('C');
Kp = [P('Kp_b') P('Kp_c') P('Kp_pv')];  Ki = [P('Ki_b') P('Ki_c') P('Ki_pv')];
rk = [P('rb') P('rc') P('rpv')];                 % ordem [b c pv]

% ponto de operacao nominal
Vk = [Vb Vc Vpv];                                % tensoes das fontes
Ik = [20 0 16];                                  % correntes [A]
al = Vk/Vdc;                                     % alpha_k = 1 - D_k

%% Malha aberta: A(d0) de (15)
Aab = [ 0       0       0       -al(1)/L(1)   0;
        0       0       0       -al(2)/L(2)   1/L(2);
        0       0       0       -al(3)/L(3)   0;
        al(1)/Cdc al(2)/Cdc al(3)/Cdc -1/(R*Cdc) 0;
        0      -1/C     0        0            0 ];

%% Malha fechada: blocos de A_cl
a = Vdc*Kp./L;                                   % 2*zeta*wni (igual nos ramos)
b = Vdc*Ki./L;                                   % wni^2
beta  = (al + Ik.*Kp)/Cdc;
delta = Ik.*Ki/Cdc;
gama  = (sum(Ik.*(Kp./rk - Vk/Vdc^2)) - 1/R)/Cdc;
nu    = Ik(2)/(Vdc*Cdc);
A11 = [ -a(1)  0      0     -a(1)/rk(1)  0;
         0    -a(2)   0     -a(2)/rk(2)  0;
         0     0     -a(3)  -a(3)/rk(3)  0;
         beta(1) beta(2) beta(3) gama    nu;
         0    -1/C    0      0           0 ];
A12 = [ diag(b); -delta; zeros(1, 3) ];
A21 = [ -eye(3), -1./rk(:), zeros(3, 1) ];
Acl = [ A11 A12; A21 zeros(3) ];

%% Autovalores, frequencia natural e amortecimento
r.eig_ab = eig(Aab);   r.eig_cl = eig(Acl);
modos = @(lam) [abs(lam)/(2*pi), -real(lam)./max(abs(lam), eps)];
fprintf('\nMalha aberta:  lambda, fn [Hz], zeta\n');
disp([real(r.eig_ab) imag(r.eig_ab) modos(r.eig_ab)]);
fprintf('Malha fechada: lambda, fn [Hz], zeta\n');
disp([real(r.eig_cl) imag(r.eig_cl) modos(r.eig_cl)]);

%% Impedancia Z(s) = -Cv (sI - A)^-1 Bl
Z = @(A, f) arrayfun(@(ff) -[0 0 0 1 zeros(1, size(A,1)-4)] * ...
    ((2j*pi*ff*eye(size(A)) - A) \ [0; 0; 0; -1/Cdc; zeros(size(A,1)-4, 1)]), f);

ftab = [1 10 40 100 1000];                       % Tabela IX
r.tabela = [ftab.' abs(Z(Aab, ftab)).' abs(Z(Acl, ftab)).'];
fprintf('f [Hz]   |Z| aberta [ohm]   |Z| fechada [ohm]\n');
fprintf('%6g   %12.4f   %14.4f\n', r.tabela.');

% conferencia com a expressao analitica (62): Zcl(0) = 0,5405 ohm
Zan = @(s) 1000*(s.^2 + 8884.4*s + 39.48e6)./(s.^3 + 5768.3*s.^2 + 41.62e6*s + 73.04e9);
fprintf('Zcl(0): numerico = %.4f ohm, analitico = %.4f ohm\n', abs(Z(Acl, 1e-6)), Zan(0));

% resposta em frequencia (admitancia: Y = 1/Z)
r.f   = logspace(-1, 4, 2000);
r.Zab = Z(Aab, r.f);   r.Zcl = Z(Acl, r.f);
r.Yab = 1./r.Zab;      r.Ycl = 1./r.Zcl;

%% Figura 11: modulo e fase de Z (a admitancia Y = 1/Z e' o espelho em dB)
figure('Color', 'w');
subplot(2, 1, 1);
semilogx(r.f, 20*log10(abs(r.Zab)), r.f, 20*log10(abs(r.Zcl)), 'LineWidth', 1);
grid on;  ylim([-60 30]);  ylabel('|Z_{out}| [dB\Omega]');
legend('Razoes ciclicas fixas', 'Malha fechada (PI + droop)', 'Location', 'northeast');
subplot(2, 1, 2);
semilogx(r.f, rad2deg(angle(r.Zab)), r.f, rad2deg(angle(r.Zcl)), 'LineWidth', 1);
grid on;  ylim([-180 180]);  yticks(-180:90:180);
ylabel('Fase [\circ]');  xlabel('Frequencia [Hz]');

%% Figura 12: autovalores
figure('Color', 'w');  hold on;  grid on;  box on;
plot(real(r.eig_ab), imag(r.eig_ab), 'o', 'MarkerSize', 6, 'LineWidth', 1);
plot(real(r.eig_cl), imag(r.eig_cl), 'x', 'MarkerSize', 8, 'LineWidth', 1.2);
xline(0, 'k');
xlabel('Parte real [s^{-1}]');  ylabel('Parte imaginaria [rad/s]');
legend('Malha aberta (5 estados)', 'Malha fechada (8 estados)', 'Location', 'northoutside');
end
