clear t;
t = tcpclient("192.168.1.101", 45678, "Timeout", 3);
writeline(t, '{"SPI":4,"Chip_ID":0,"Channel":1,"Request":"Amplitude_Phase"}');