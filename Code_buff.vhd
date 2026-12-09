clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% Отправляем команду, где ВСЕ ДАННЫЕ = 0 (Канал 0, Амплитуда 0, Фаза 0)
while true
    writeline(t, '{"SPI":4,"Chip_ID":0,"Channel":0,"Amplitude":0,"Phase":0,"LDAC":1}');
    pause(0.01);
end