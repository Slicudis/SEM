
# The Sonar Entertainment Machine
The Sonar Entertainment Machine (SEM) is a SystemVerilog implementation of Mattbatwing's BatPU2 Computer
used for his series "Let's make a Redstone Computer!", but adapted for FPGAs and ASICs instead of redstone. This was challenging to achieve since the rules of redstone logic are very different to the rules of real-life logic. \

## Original vs SEM: CPU Circuitry
Original: \
![original_cpu](docs/readme_src/cpu_redstone_view.png "Original circuit")
SEM: \
![original_cpu](docs/readme_src/cpu_rtl_view.png "RTL circuit")

## Original vs SEM: User interface screen
Original: \
![original_maze](docs/readme_src/maze_redstone_view.png "Original maze")

SEM: \
![original_cpu](docs/readme_src/maze_uart_view.png "SEM Maze")
# How to set up the SEM
To use the SEM, write a toplevel module (Or modify rtl/toplevel.sv) where rtl/soc/soc.sv is instantiated. The SOC module contains all the elements used by SEM. \
To make things easier, I set up a Quartus project where everything is already configured, following the recommended DE0-Nano pin configuration and SOC parameters. You will only have to set toplevel.sv as the toplevel.

# Recommended DE0-Nano pin configuration
TX = GPIO2 (A2) \
RX = GPIO4 (B3) 

# Recommended SOC parameters
BAUD_RATE = 76800 \
CLOCK_FREQ = 1228800

# Documentation
If you are looking forward to learning more about the Sonar Entertainment Machine, go to the docs folder and open the PDF file that is provided.