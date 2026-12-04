clear t;
% Подключаемся заново
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% Спокойный цикл опроса
while true
    % Шлем запрос: SPI 3, Chip_ID 0
    writeline(t, '{"SPI":3,"Chip_ID":0,"Channel":0,"Request":"Amplitude_Phase"}');
    
    % Обязательная пауза 10 миллисекунд (плата успеет обработать и не захлебнется!)
    pause(0.01);
    
    % Вычитываем ответ, чтобы буфер не забивался
    while t.NumBytesAvailable > 0
        readline(t);
    end
end