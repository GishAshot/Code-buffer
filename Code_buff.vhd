clear t;
disp("Подключение к плате...");
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while t.NumBytesAvailable > 0, readline(t); end

disp(">>> СТАРТ ТОТАЛЬНОГО СКАНИРОВАНИЯ ВСЕХ ЛИНИЙ И ЧИПОВ <<<");

total_found = 0;

for s = 0:11          % Линии SPI: 0..11
    disp(sprintf("--- Проверка линии SPI: %d ---", s));
    for c = 0:15      % Адреса Chip_ID: 0..15
        for ch = 0:7  % Каналы: 0..7
            
            % 1. Отправляем команду записи: Канал ch, Ампл 25, Фаза 45
            cmd_write = sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Amplitude":25,"Phase":45,"LDAC":1}', s, c, ch);
            writeline(t, cmd_write);
            pause(0.003);
            
            % 2. Отправляем запрос чтения
            cmd_read = sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Request":"Amplitude_Phase"}', s, c, ch);
            writeline(t, cmd_read);
            pause(0.005);
            
            % 3. Проверяем ответ
            while t.NumBytesAvailable > 0
                r = readline(t);
                % Если ответ НЕ нулевой и НЕ пустой:
                if ~contains(r, '"Amplitude":0,"Phase":0') && contains(r, '"Amplitude"')
                    disp("******************************************************");
                    disp(sprintf("!!! НАЙДЕН РАБОЧИЙ ЧИП на SPI %d, Chip_ID %d, Канал %d !!!", s, c, ch));
                    disp("ОТВЕТ: " + r);
                    disp("******************************************************");
                    total_found = total_found + 1;
                end
            end
            
        end
    end
end

disp(sprintf(">>> СКАНИРОВАНИЕ ОКОНЧЕНО! Найдено живых ответов: %d <<<", total_found));