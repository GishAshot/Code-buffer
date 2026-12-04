clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

% Бесконечный цикл опроса ВСЕХ линий и ВСЕХ чипов
while true
    for s = 0:11          % перебираем линии SPI с 0 по 11
        for c = 0:15      % перебираем адреса чипов Chip_ID с 0 по 15
            % Отправляем команду: "Чип с адресом C на линии S, отдай фазу и амплитуду!"
            writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', s, c));
        end
    end
end