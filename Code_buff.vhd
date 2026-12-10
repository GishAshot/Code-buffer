clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);

while true
    writeline(t, '{"SPI":3,"Chip_ID":0,"Channel":0,"Amplitude":0,"Phase":0,"LDAC":1}');
    pause(0.01);
end