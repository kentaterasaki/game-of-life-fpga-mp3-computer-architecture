# Computer Architecture: Miniproject 3 - Conway's Game of Life on RGB LED Matrix

The goal of this project is to design and implement a digital circuit using SystemVerilog that plays a colorful variant of Conway's Game of Life on an 8×8 grid with cyclic boundary conditions. The circuit displays the succession of board states on an 8×8 WS2812B RGB LED matrix in a visually interesting way. 

For this implementation, I implemented three independent Games of Life played simultaneously on the same grid, with each game displayed on the red, green, and blue LED channels respectively. When a cell is alive in multiple games simultaneously, the colors blend to create additional colors (cyan, magenta, yellow, and white). The initial patterns used are:
- **Glider** pattern (moving diagonal pattern)
- **Stable Box** pattern (2×2 still life)
- **Lightweight Spaceship (LWSS)** pattern (moving horizontal pattern)

The project includes a SystemVerilog test bench with simulation results using Icarus Verilog (iverilog) to demonstrate that the circuit correctly implements Conway's Game of Life succession rules. The initial grid states are specified using $memh files, and the implementation runs on an iCE40UP5K FPGA (iceBlinkPico board).


Here is the link to the [video demo](https://drive.google.com/file/d/1RKPSE27gsKGJ7lvrkKwvBnrCYkn6sanB/view?usp=sharing)