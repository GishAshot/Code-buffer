clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

disp("Ищем реальный чип...");

for s = 0:11
    for c = 0:15
        % 1. Шлем запись уникальных значений
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Amplitude":29,"Phase":41,"LDAC":1}', s, c));
        pause(0.005);
        
        % 2. Читаем обратно
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', s, c));
        pause(0.01);
        
        while t.NumBytesAvailable > 0
            r = readline(t);
            % Ищем ТОЛЬКО те строки, где вернулись наши 29 и 41!
            if contains(r, '"Amplitude":29') && contains(r, '"Phase":41')
                disp("************************************************");
                disp(" НАШЕЛ РЕАЛЬНЫЙ ЧИП ПРИБОРХОДЯЩИЙ: " + r);
                disp("************************************************");
            end
        end
    end
end
disp("Поиск по уникальному коду завершен!");