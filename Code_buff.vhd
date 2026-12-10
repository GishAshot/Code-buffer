clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while true
    for s = 0:11
        writeline(t, sprintf('{"SPI":%d,"Chip_ID":0,"Channel":0,"Amplitude":31,"Phase":63,"LDAC":1}', s));
        pause(0.02);
        while t.NumBytesAvailable > 0, readline(t); end
    end
end