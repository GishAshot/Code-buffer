while true
    for c = 0:15
        writeline(t, sprintf('{"SPI":3,"Chip_ID":%d,"Channel":0,"Request":"Amplitude_Phase"}', c));
        pause(0.005);
        while t.NumBytesAvailable > 0, readline(t); end
    end
end