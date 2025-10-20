// Game of Life LED matrix top level
module top(
    input logic     clk, 
    input logic     SW, 
    input logic     BOOT, 
    output logic    _48b, 
    output logic    _45a
);

    logic [7:0] red_data;
    logic [7:0] green_data;
    logic [7:0] blue_data;

    logic [5:0] pixel;
    logic [4:0] frame;

    logic [23:0] shift_reg = 24'd0;
    logic load_sreg;
    logic transmit_pixel;
    logic shift;
    logic ws2812b_out;
    logic update_gen;

    logic pixel_alive_red;    // Red channel - Glider
    logic pixel_alive_green;  // Green channel - Lightweight Spaceship
    logic pixel_alive_blue;   // Blue channel - Block

    // Game of Life module - Red channel (Glider)
    game_of_life #(.PATTERN(2'd0)) gol_red (
        .clk(clk),
        .update_gen(update_gen),
        .pixel(pixel),
        .pixel_alive(pixel_alive_red)
    );

    // Game of Life module - Green channel (Lightweight Spaceship)
    game_of_life #(.PATTERN(2'd2)) gol_green (
        .clk(clk),
        .update_gen(update_gen),
        .pixel(pixel),
        .pixel_alive(pixel_alive_green)
    );

    // Game of Life module - Blue channel (Block)
    game_of_life #(.PATTERN(2'd1)) gol_blue (
        .clk(clk),
        .update_gen(update_gen),
        .pixel(pixel),
        .pixel_alive(pixel_alive_blue)
    );

    // Color assignment - combine all three games
    assign red_data = pixel_alive_red ? 8'hFF : 8'h00;
    assign green_data = pixel_alive_green ? 8'hFF : 8'h00;
    assign blue_data = pixel_alive_blue ? 8'hFF : 8'h00;

    // WS2812B driver
    ws2812b u4 (
        .clk            (clk), 
        .serial_in      (shift_reg[23]), 
        .transmit       (transmit_pixel), 
        .ws2812b_out    (ws2812b_out), 
        .shift          (shift)
    );

    // Controller  
    controller u5 (
        .clk            (clk), 
        .load_sreg      (load_sreg), 
        .transmit_pixel (transmit_pixel), 
        .pixel          (pixel), 
        .frame          (frame),
        .update_gen     (update_gen)
    );

    // Shift register
    always_ff @(posedge clk) begin
        if (load_sreg) begin
            unique case ({ SW, BOOT })
                2'b00:
                    shift_reg <= { green_data, 16'd0 };
                2'b01:
                    shift_reg <= { 8'd0, red_data, 8'd0 };
                2'b10:
                    shift_reg <= { 16'd0, blue_data };
                2'b11:
                    shift_reg <= { green_data, red_data, blue_data };
            endcase
        end
        else if (shift) begin
            shift_reg <= { shift_reg[22:0], 1'b0 };
        end
    end

    assign _48b = ws2812b_out;
    assign _45a = ~ws2812b_out;

endmodule

