filename = top
pcf_file = constraints/pins.pcf
src_files = src/top.sv src/game_of_life.sv src/controller.sv src/ws2812b.sv

build:
	yosys -p "synth_ice40 -top top -json $(filename).json" $(src_files)
	nextpnr-ice40 --up5k --package sg48 --json $(filename).json --pcf $(pcf_file) --asc $(filename).asc
	icepack $(filename).asc $(filename).bin

prog: #for sram
	dfu-util --device 1d50:6146 --alt 0 -D $(filename).bin -R

sim:
	mkdir -p simulation/output
	iverilog -g2012 -o simulation/output/game_of_life_tb \
		src/top.sv src/game_of_life.sv src/controller.sv src/ws2812b.sv \
		simulation/game_of_life_tb.sv
	vvp simulation/output/game_of_life_tb

clean:
	rm -rf $(filename).blif $(filename).asc $(filename).json $(filename).bin simulation/output/*
