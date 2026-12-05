function [ib_ref, ipv_ref, ic_ref, Jstar, vdc_ref] = droop(vdc, vc, iR)
%#codegen
% Malha externa: droop de tensao (resistencia virtual) em cada conversor.
% A referencia de corrente de cada indutor cai linearmente com vdc:
%       i*_k = (V0_k - vdc) / r_k
% Valores iguais aos da inicializacao do modelo (secao 7).
% Bloco com Sample time = 1e-6 (mesmo passo dos PI de corrente).

V0b  = 420;  rb  = 1.00;   % bateria 1a vida: 20 A em vdc = 400 V
V0pv = 420;  rpv = 1.25;   % bateria 2a vida: 16 A em vdc = 400 V
V0c  = 400;  rc  = 1.00;   % ultracapacitor: 0 A em 400 V; atua se vdc < 400 V
Vb   = 200;  Vpv = 250;    % tensoes das baterias [V]

ib_ref  = (V0b  - vdc)/rb;
ipv_ref = (V0pv - vdc)/rpv;
ic_ref  = (V0c  - vdc)/rc;

% Apenas para monitoracao (nao entram no controle):
v     = max(vdc, 1);
Jstar = (Vb*ib_ref + Vpv*ipv_ref + vc*ic_ref)/v;   % corrente total pedida ao barramento
% tensao de regime prevista pela caracteristica droop para a carga medida iR
gb = Vb/rb;  gpv = Vpv/rpv;  gc = max(vc, 1)/rc;
vdc_ref = (gb*V0b + gpv*V0pv + gc*V0c)/(gb + gpv + gc + iR);
end
