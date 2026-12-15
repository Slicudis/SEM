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