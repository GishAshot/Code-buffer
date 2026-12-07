clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% 1. Записываем в Канал 0 амплитуду 31 и фазу 63
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":0,"Amplitude":31,"Phase":63,"LDAC":1}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% 2. Читаем обратно из Канала 0
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":0,"Request":"Amplitude_Phase"}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end