clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while t.NumBytesAvailable > 0, readline(t); end

% Шаг 1. ВКЛЮЧАЕМ ВСЕ КАНАЛЫ (State_Channel = все единицы)
disp("--- 1. ВКЛЮЧЕНИЕ КАНАЛОВ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"State_Channel":[1,1,1,1,1,1,1,1]}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% Шаг 2. Проверяем, включились ли они?
disp("--- 2. ПРОВЕРКА СОСТОЯНИЯ КАНАЛОВ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"Request":"State_Channel"}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% Шаг 3. Записываем фазу 45, амплитуду 25 (с LDAC=1)
disp("--- 3. ЗАПИСЬ АМПЛИТУДЫ И ФАЗЫ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":1,"Amplitude":25,"Phase":45,"LDAC":1}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% Шаг 4. Читаем обратно
disp("--- 4. ЧТЕНИЕ ---");
writeline(t, '{"SPI":4,"Chip_ID":6,"Channel":1,"Request":"Amplitude_Phase"}');
pause(0.1);
while t.NumBytesAvailable > 0, disp(readline(t)); end