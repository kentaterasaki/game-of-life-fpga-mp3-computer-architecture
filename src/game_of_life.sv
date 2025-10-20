module game_of_life #(
    parameter [1:0] PATTERN = 2'd0  // 0=glider, 1=block, 2=lightweight_spaceship
)(
    input logic clk,
    input logic update_gen,           // pulse to compute next generation
    input logic [5:0] pixel,          // which pixel to read (for display)
    output logic pixel_alive          // is this pixel alive?
);
    
    // Current board state
    logic [7:0] board [0:7];
    
    initial begin
        case (PATTERN)
            2'd0: $readmemh("memory/glider.mem", board);     // Glider
            2'd1: $readmemh("memory/block.mem", board);      // Block pattern
            2'd2: $readmemh("memory/lwss.mem", board);       // Lightweight Spaceship (LWSS)
        endcase
    end


    
    // Next generation buffer
    logic [7:0] next_board [0:7];
    
    // Variables for neighbor counting
    logic [2:0] x_left, x_right, y_up, y_down;
    logic [3:0] neighbors;
    
    // Convert pixel index to x,y
    logic [2:0] display_x, display_y;
    assign display_y = pixel[5:3];  // top 3 bits
    assign display_x = pixel[2:0];  // bottom 3 bits
    
    // Output current state for display
    assign pixel_alive = board[display_y][display_x];
    
    always_comb begin
        for (int y = 0; y < 8; y++) begin
            for (int x = 0; x < 8; x++) begin
                // Compute neighbor coordinates with wraparound
                x_left = (x == 0) ? 3'd7 : x - 1;
                x_right = (x == 7) ? 3'd0 : x + 1;
                y_up = (y == 0) ? 3'd7 : y - 1;
                y_down = (y == 7) ? 3'd0 : y + 1;
                
                // Count all 8 neighbors
                neighbors = board[y_up][x_left] + board[y_up][x] + board[y_up][x_right] +
                           board[y][x_left] + board[y][x_right] +
                           board[y_down][x_left] + board[y_down][x] + board[y_down][x_right];
                
                // Apply Game of Life rules
                if (board[y][x] == 1'b1) begin
                    // Cell is alive
                    if (neighbors < 4'd2 || neighbors > 4'd3)
                        next_board[y][x] = 1'b0;  // Dies from under/overpopulation
                    else
                        next_board[y][x] = 1'b1;  // Survives
                end else begin
                    // Cell is dead
                    if (neighbors == 4'd3)
                        next_board[y][x] = 1'b1;  // Birth
                    else
                        next_board[y][x] = 1'b0;  // Stays dead
                end
            end
        end
    end

    // When update_gen pulses, copy next_board to board
    always_ff @(posedge clk) begin
        if (update_gen) begin
            for (int i = 0; i < 8; i++) begin
                board[i] <= next_board[i];
            end
        end
    end
      
endmodule