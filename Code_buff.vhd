clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

disp("Опрос ВСЕХ Chip_ID (0..15) строго на SPI: 3 ...");

for c = 0:15
    % Очищаем буфер перед каждым запросом
    while t.NumBytesAvailable > 0, readline(t); end
    
    % Шлем запрос чтения для чипа 'c' на линии SPI 3
    cmd = sprintf('{"SPI":3,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', c);
    writeline(t, cmd);
    
    % Ждем полсекунды ответ
    pause(0.05);
    
    % Выводим на экран СЫРОЙ ответ от платы, если он есть
    while t.NumBytesAvailable > 0
        r = readline(t);
        disp(sprintf('-> Ответ от Chip_ID %d: %s', c, r));
    end
end

disp("Сканирование SPI 3 завершено!");