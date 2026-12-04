clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
for s = 0:11
    for c = 0:15
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Amplitude":31,"Phase":63,"LDAC":1}', s, c));
        pause(0.05);
        while t.NumBytesAvailable > 0, readline(t); end
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', s, c));
        pause(0.05);
        while t.NumBytesAvailable > 0
            r = readline(t);
            if contains(r, '"Channel":0,"Amplitude":31,"Phase":63')
                disp("НАШЕЛ ЖИВОЙ ЧИП: " + r);
            end
        end
    end
end
disp("Поиск завершен!");