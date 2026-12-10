clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% СТРОГО ОДИН ЗАПРОС ЧТЕНИЯ (БЕЗ ЗАПИСИ!)
disp("Отправляем ЧИСТЫЙ запрос чтения...");
writeline(t, '{"SPI":4,"Chip_ID":0,"Channel":0,"Request":"Amplitude_Phase"}');
pause(0.1);

while t.NumBytesAvailable > 0
    disp("РЕАЛЬНЫЙ ОТВЕТ: " + readline(t));
end