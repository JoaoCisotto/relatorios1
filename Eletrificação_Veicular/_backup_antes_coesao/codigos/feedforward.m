function dff = feedforward(vdc, vc, prm)
dff = 1 - [prm(1); max(vc, 1); prm(2)]/max(vdc, 1);
