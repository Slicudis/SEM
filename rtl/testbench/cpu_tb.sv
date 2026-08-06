`include "ctrl_pckg.sv"
module cpu_tb (
    input wire clk,
    input wire clk_en,
    input wire sync_rst
);

    int cycles = 0;
    always_ff @(posedge clk) cycles <= cycles + 1;

    wire irom_req;
    wire [9:0] irom_addr;

    reg [15:0] sim_irom [1023:0];
    reg [15:0] irom_buffer;

    always_ff @(posedge clk) begin
        if(clk_en && irom_req) begin
            irom_buffer <= sim_irom[irom_addr];
        end
    end

    wire ram_req;
    wire ram_rw;
    wire [7:0] ram_addr;
    wire [7:0] ram_wdata;
    
    reg [7:0] sim_ram [255:0];
    reg [7:0] ram_data_buffer;
    reg       ram_data_rdy;

    always_ff @(posedge clk) begin
        if(sync_rst) ram_data_rdy <= 0;
        if(clk_en) begin
            ram_data_buffer <= sim_ram[ram_addr];
            ram_data_rdy <= ram_req && !ram_rw;
            if(ram_req && ram_rw) begin
                sim_ram[ram_addr] <= ram_wdata;
            end
        end
    end
    
    cpu cpu (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_inst_req(irom_req),
        .o_inst_addr(irom_addr),
        .i_inst(irom_buffer),
        .o_data_req(ram_req),
        .o_data_rw(ram_rw),
        .o_data_addr(ram_addr),
        .o_data(ram_wdata),
        .i_data_rdy(ram_data_rdy),
        .i_data(ram_data_buffer)
    );

    initial begin
        $readmemh("/mnt/e/Programacion/Projects/Hardware/DE0-BPU2/rtl/testbench/cpu_tb_irom.hex", sim_irom);
    end
    

endmodule : cpu_tb