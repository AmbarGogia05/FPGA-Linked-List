# Clock signal
set_property PACKAGE_PIN W5 [get_ports clk]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# Switches
# SW7-SW0: 8-bit input number
set_property PACKAGE_PIN V17 [get_ports {data[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[0]}]
set_property PACKAGE_PIN V16 [get_ports {data[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[1]}]
set_property PACKAGE_PIN W16 [get_ports {data[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[2]}]
set_property PACKAGE_PIN W17 [get_ports {data[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[3]}]
set_property PACKAGE_PIN W15 [get_ports {data[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[4]}]
set_property PACKAGE_PIN V15 [get_ports {data[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[5]}]
set_property PACKAGE_PIN W14 [get_ports {data[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[6]}]
set_property PACKAGE_PIN W13 [get_ports {data[7]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {data[7]}]

# SW15-SW13 3-bit operation
set_property PACKAGE_PIN U1 [get_ports {operation[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {operation[0]}]
set_property PACKAGE_PIN T1 [get_ports {operation[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {operation[1]}]
set_property PACKAGE_PIN R2 [get_ports {operation[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {operation[2]}]

##7 segment display
set_property PACKAGE_PIN W7 [get_ports {cathodes[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[0]}]
set_property PACKAGE_PIN W6 [get_ports {cathodes[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[2]}]
set_property PACKAGE_PIN U8 [get_ports {cathodes[6]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[6]}]
set_property PACKAGE_PIN V8 [get_ports {cathodes[4]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[4]}]
set_property PACKAGE_PIN U5 [get_ports {cathodes[5]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[5]}]
set_property PACKAGE_PIN V5 [get_ports {cathodes[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[1]}]
set_property PACKAGE_PIN U7 [get_ports {cathodes[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {cathodes[3]}]

set_property PACKAGE_PIN V7 [get_ports dp]							
	set_property IOSTANDARD LVCMOS33 [get_ports dp]

set_property PACKAGE_PIN U2 [get_ports {anodes[0]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anodes[0]}]
set_property PACKAGE_PIN U4 [get_ports {anodes[1]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anodes[1]}]
set_property PACKAGE_PIN V4 [get_ports {anodes[2]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anodes[2]}]
set_property PACKAGE_PIN W4 [get_ports {anodes[3]}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {anodes[3]}]

##Buttons
set_property PACKAGE_PIN U18 [get_ports resetSignal]						
	set_property IOSTANDARD LVCMOS33 [get_ports resetSignal]
	
# LEDs
set_property PACKAGE_PIN U16 [get_ports {overflow}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {overflow}]
set_property PACKAGE_PIN E19 [get_ports {underflow}]					
	set_property IOSTANDARD LVCMOS33 [get_ports {underflow}]

