`timescale 10ns/10ns

module led_matrix_tb;

    logic clk = 0;
    logic SW = 1'b1;
    logic BOOT = 1'b1;
    logic _48b, _45a;
    
    integer md_file;
    integer generation_count = 0;

    top u0 (
        .clk            (clk), 
        .SW             (SW), 
        .BOOT           (BOOT), 
        ._48b           (_48b), 
        ._45a           (_45a)
    );

    initial begin
        $dumpfile("simulation/output/led_matrix.vcd");
        $dumpvars(0, led_matrix_tb);
        
        md_file = $fopen("simulation/output/simulation_results.md", "w");
        
        $fwrite(md_file, "# Game of Life Simulation Results\n\n");
        $fwrite(md_file, "Three independent Game of Life simulations running simultaneously:\n");
        $fwrite(md_file, "- **Red Channel**: Glider pattern\n");
        $fwrite(md_file, "- **Green Channel**: Lightweight Spaceship (LWSS)\n");
        $fwrite(md_file, "- **Blue Channel**: 2×2 Block oscillator\n\n");
        $fwrite(md_file, "---\n\n");
        
        // Print initial board state
        $fwrite(md_file, "## Generation 0 (Initial State)\n\n");
        print_board_md();
        
        // Wait for a few generations and print board states
        repeat(30) begin
            @(posedge u0.update_gen);  // Wait for generation update
            #100;  // Small delay to let update complete
            generation_count = generation_count + 1;
            $fwrite(md_file, "## Generation %0d\n\n", generation_count);
            print_board_md();
        end
        
        $fwrite(md_file, "\n---\n\n");
        $fwrite(md_file, "**Simulation Complete!** Total generations simulated: %0d\n", generation_count);
        
        $fclose(md_file);
        $display("\nSimulation complete! Results written to simulation/output/simulation_results.md");
        $finish;
    end

    always begin
        #4
        clk = ~clk;
    end
    
    task print_board_md;
        integer y, x;
        begin
            // Red Channel
            $fwrite(md_file, "### 🔴 Red Channel (Glider)\n\n");
            $fwrite(md_file, "```\n");
            for (y = 0; y < 8; y = y + 1) begin
                for (x = 0; x < 8; x = x + 1) begin
                    if (u0.gol_red.board[y][x])
                        $fwrite(md_file, "█ ");
                    else
                        $fwrite(md_file, "· ");
                end
                $fwrite(md_file, "\n");
            end
            $fwrite(md_file, "```\n\n");
            
            // Green Channel
            $fwrite(md_file, "### 🟢 Green Channel (Lightweight Spaceship)\n\n");
            $fwrite(md_file, "```\n");
            for (y = 0; y < 8; y = y + 1) begin
                for (x = 0; x < 8; x = x + 1) begin
                    if (u0.gol_green.board[y][x])
                        $fwrite(md_file, "█ ");
                    else
                        $fwrite(md_file, "· ");
                end
                $fwrite(md_file, "\n");
            end
            $fwrite(md_file, "```\n\n");
            
            // Blue Channel
            $fwrite(md_file, "### 🔵 Blue Channel (Block Oscillator)\n\n");
            $fwrite(md_file, "```\n");
            for (y = 0; y < 8; y = y + 1) begin
                for (x = 0; x < 8; x = x + 1) begin
                    if (u0.gol_blue.board[y][x])
                        $fwrite(md_file, "█ ");
                    else
                        $fwrite(md_file, "· ");
                end
                $fwrite(md_file, "\n");
            end
            $fwrite(md_file, "```\n\n");
            $fwrite(md_file, "---\n\n");
        end
    endtask

endmodule

