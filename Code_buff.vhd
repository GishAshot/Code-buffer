clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

disp("Запуск сканирования всех SPI (0..11) и чипов (0..15)...");

for s = 0:11          % Пробегаем все 12 линий SPI
    for c = 0:15      % Пробегаем все 16 адресов чипов
        % Шлем запрос чтения
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', s, c));
        pause(0.015);  % Короткая пауза для платы
        
        % Проверяем, есть ли ответ
        while t.NumBytesAvailable > 0
            r = readline(t);
            % Если плата ответила НЕ нулями — выводим на экран!
            if ~contains(r, '"Amplitude":0,"Phase":0')
                disp(">>> НАШЕЛ ОТВЕТ: " + r);
            end
        end
    end
end

disp("Сканирование завершено!");