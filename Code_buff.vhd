clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% 1. Очищаем мусор из буфера
while t.NumBytesAvailable > 0, readline(t); end

% 2. Пишем в чип тестовые значения: фаза 63, амплитуда 31
disp("--- ОТПРАВКА ЗАПИСИ ---");
writeline(t, '{"SPI":4,"Chip_ID":0,"Channel":0,"Amplitude":31,"Phase":63,"LDAC":1}');
pause(0.05);
while t.NumBytesAvailable > 0, disp(readline(t)); end

% 3. Читаем обратно!
disp("--- ЧТЕНИЕ ОБРАТНО ---");
writeline(t, '{"SPI":4,"Chip_ID":0,"Channel":0,"Request":"Amplitude_Phase"}');
pause(0.05);
while t.NumBytesAvailable > 0
    disp(readline(t));
end