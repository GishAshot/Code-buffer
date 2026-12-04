clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
while true
    writeline(t, '{"SPI":0,"Chip_ID":0,"Channel":0,"Amplitude":31,"Phase":63,"LDAC":1}');
    pause(0.1);
    writeline(t, '{"SPI":0,"Chip_ID":0,"Channel":0,"Request":"Amplitude_Phase"}');
    pause(0.1);
end