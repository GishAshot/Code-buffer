clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% 1. Очищаем старые остатки из буфера
while t.NumBytesAvailable > 0, readline(t); end

% 2. ЗАПИСЫВАЕМ: Чип 6, Канал 1, Амплитуда 25, Фаза 45
disp("--- ЗАПИСЬ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":1,"Amplitude":25,"Phase":45,"LDAC":1}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% 3. ЧИТАЕМ ОБРАТНО: Чип 6, Канал 1
disp("--- ЧТЕНИЕ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":1,"Request":"Amplitude_Phase"}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end