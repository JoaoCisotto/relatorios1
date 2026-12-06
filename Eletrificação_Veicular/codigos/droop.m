function [ib_ref, ipv_ref, ic_ref, Jstar, vdc_ref] = droop(vdc, vc, iR)

V0b  = 420;   % bateria 1a vida: 20 A em vdc = 400 V
rb  = 1.00;   
V0pv = 420;   % bateria 2a vida: 16 A em vdc = 400 V
rpv = 1.25;   
V0c  = 400;   % ultracapacitor: 0 A em 400 V; atua se vdc < 400 V
rc  = 1.00;   
Vb   = 200;   %tensoes das baterias 
Vpv = 250;    

ib_ref  = (V0b  - vdc)/rb;
ipv_ref = (V0pv - vdc)/rpv;
ic_ref  = (V0c  - vdc)/rc;

v     = max(vdc, 1);
Jstar = (Vb*ib_ref + Vpv*ipv_ref + vc*ic_ref)/v;   % corrente total pedida ao barramento
%tensao de regime prevista pela caracteristica droop para a carga medida iR
gb = Vb/rb;  gpv = Vpv/rpv;  gc = max(vc, 1)/rc;
vdc_ref = (gb*V0b + gpv*V0pv + gc*V0c)/(gb + gpv + gc + iR);
end
