clear t;
% 1. Подключаемся к плате
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% 2. Непрерывный опрос чипов 0..15 на SPI 4
while true
    for c = 0:15
        % Шлем запрос чтения для чипа 'c' на линии SPI 4
        writeline(t, sprintf('{"SPI":4,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', c));
        
        % Микропауза, чтобы плата успевала передавать
        pause(0.005);
        
        % Очищаем входящий буфер
        while t.NumBytesAvailable > 0
            readline(t);
        end
    end
end