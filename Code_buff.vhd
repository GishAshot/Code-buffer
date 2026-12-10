clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while t.NumBytesAvailable > 0, readline(t); end

disp(">>> ЖЕСТКИЙ ПОИСК РЕАЛЬНОГО ЧИПА (Ампл 25, Фаза 45) <<<");

found = false;

for s = 0:11          % Линии SPI: 0..11
    fprintf("Линия SPI %d... ", s);
    for c = 0:15      % Chip_ID: 0..15
        for ch = 0:7  % Каналы: 0..7
            
            % 1. Запись
            writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Amplitude":25,"Phase":45,"LDAC":1}', s, c, ch));
            pause(0.002);
            
            % 2. Чтение
            writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Request":"Amplitude_Phase"}', s, c, ch));
            pause(0.004);
            
            % 3. Проверка строго на 25 и 45
            while t.NumBytesAvailable > 0
                r = readline(t);
                if contains(r, '"Amplitude":25') && contains(r, '"Phase":45')
                    fprintf("\n==================================================\n");
                    fprintf(">>> БИНГО! ЭТО РЕАЛЬНЫЙ ЧИП: SPI %d, Chip_ID %d, Канал %d <<<\n", s, c, ch);
                    disp("ОТВЕТ: " + r);
                    fprintf("==================================================\n");
                    found = true;
                end
            end
            
        end
    end
    fprintf("проверено.\n");
end

if ~found
    disp(">>> РЕЗУЛЬТАТ: Ни один чип не подтвердил запись 25/45. Все чипы молчат. <<<");
else
    disp(">>> РЕЗУЛЬТАТ: Настоящие чипы найдены! <<<");
end