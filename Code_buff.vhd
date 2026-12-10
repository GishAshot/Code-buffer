clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while t.NumBytesAvailable > 0, readline(t); end

while true
    for s = 3:5
        for c = 0:15
            for ch = 0:7
                writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Amplitude":31,"Phase":63,"LDAC":1}', s, c, ch));
                pause(0.002);
                writeline(t, sprintf('{"SPI":%d,"Chip_ID":%d,"Channel":%d,"Request":"Amplitude_Phase"}', s, c, ch));
                pause(0.002);
                while t.NumBytesAvailable > 0
                    r = readline(t);
                    if ~contains(r, '"Amplitude":0,"Phase":0') && contains(r, '"Amplitude"')
                        disp(r);
                    end
                end
            end
        end
    end
end