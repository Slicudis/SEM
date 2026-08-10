module soc #(
    parameter     CLK_FREQ = 100000000,
    parameter     BAUD_RATE = 9600,
    parameter bit DEBUG_MODE = 0
)(
    input wire i_clk,
    input wire i_clk_en,
    input wire i_sync_rst,
    
    input  wire i_rx,
    output wire o_tx 
);

    wire       pmu_o_busy;
    wire [7:0] pmu_o_data;

    wire       pmu_i_req;
    wire       pmu_i_rw;
    wire [3:0] pmu_i_opcode;
    wire [7:0] pmu_i_wdata;

    wire       pmu_o_global_rst;
    wire [2:0] pmu_o_rom_sel;

    pmu #(
        .UART_BAUDRATE (BAUD_RATE),
        .CLOCK_FREQ    (CLK_FREQ),
        .DEBUG_MODE    (DEBUG_MODE)
    ) pmu (
        .i_clk        (i_clk),
        .i_clk_en     (i_clk_en),
        .i_sync_rst   (i_sync_rst || pmu_o_global_rst),
        .i_req        (pmu_i_req),
        .i_rw         (pmu_i_rw),
        .i_opcode     (pmu_i_opcode),
        .i_wdata      (pmu_i_wdata),
        .o_busy       (pmu_o_busy),
        .o_data       (pmu_o_data),
        .o_global_rst (pmu_o_global_rst),
        .o_rom_sel    (pmu_o_rom_sel),
        .i_uart_rx    (i_rx),
        .o_uart_tx    (o_tx)
    );

    wire       mem_i_req;
    wire       mem_i_rw;
    wire [7:0] mem_i_addr;
    wire [7:0] mem_i_data;
    wire [7:0] mem_o_data;

    wire       mem_o_rst_busy;

    mmio_manager mmio_manager (
        .i_clk        (i_clk),
        .i_clk_en     (i_clk_en),
        .i_sync_rst   (i_sync_rst || pmu_o_global_rst),
        .i_req        (mem_i_req),
        .i_rw         (mem_i_rw),
        .i_addr       (mem_i_addr),
        .i_data       (mem_i_data),
        .o_data       (mem_o_data),
        .o_pmu_req    (pmu_i_req),
        .o_pmu_rw     (pmu_i_rw),
        .o_pmu_opcode (pmu_i_opcode),
        .o_pmu_wdata  (pmu_i_wdata),
        .i_pmu_busy   (pmu_o_busy),
        .i_pmu_data   (pmu_o_data),
        .o_rst_busy   (mem_o_rst_busy)
    );

    wire        cpu_o_inst_req;
    wire [9:0]  cpu_o_inst_addr;
    wire [15:0] cpu_i_inst;

    cpu cpu (
        .i_clk       (i_clk),
        .i_clk_en    (i_clk_en && !pmu_o_busy && !mem_o_rst_busy),
        .i_sync_rst  (i_sync_rst || pmu_o_global_rst),
        .o_inst_req  (cpu_o_inst_req),
        .o_inst_addr (cpu_o_inst_addr),
        .i_inst      (cpu_i_inst),
        .o_data_req  (mem_i_req),
        .o_data_rw   (mem_i_rw),
        .o_data_addr (mem_i_addr),
        .o_data      (mem_i_data),
        .i_data      (mem_o_data)
    );

   inst_rom #(
    .TB_MODE (DEBUG_MODE)
   ) inst_rom (
    .i_clk     (i_clk),
    .i_clk_en  (i_clk_en),
    .i_rom_sel (pmu_o_rom_sel),
    .i_req     (cpu_o_inst_req),
    .i_addr    (cpu_o_inst_addr),
    .o_data    (cpu_i_inst)
   );


endmodule : soc