function dx = equacoes(x, u, R, prm)
% Equacoes de estado do item c). x = [ib; ic; ipv; vdc; vc]
% u = q (0/1, chave inferior ligada) na etapa 2, ou d na etapa 3
Vb = prm(1); Vpv = prm(2); L = [prm(3); prm(4); prm(5)];
Cdc = prm(6); C = prm(7);
a  = 1 - double(u(:));
dx = [ (Vb   - a(1)*x(4))/L(1);
       (x(5) - a(2)*x(4))/L(2);
       (Vpv  - a(3)*x(4))/L(3);
       (a(1)*x(1) + a(2)*x(2) + a(3)*x(3) - x(4)/R)/Cdc;
       -x(2)/C ];
