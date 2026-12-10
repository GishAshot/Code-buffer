clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while true
    writeline(t, '{"SPI":3,"Chip_ID":15,"Channel":7,"Amplitude":31,"Phase":63,"LDAC":1}');
    pause(0.01);
end