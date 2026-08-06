module inst_rom #(
    parameter string ROMFILEPATH = "E:/Programacion/Projects/Hardware/DE0-BPU2/rtl/soc/inst_rom/rom.bin"
)(
    input  wire        i_clk,
    input  wire        i_clk_en,
    
    input  wire        i_req,
    input  wire [9:0]  i_addr,

    output wire [15:0] o_data
); 

    (*ramstyle = "m9k"*)
    reg [15:0] inst_rom [1023:0];
    reg [15:0] read_buffer;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_req) begin
            read_buffer <= inst_rom[i_addr];
        end
    end

    initial begin
        $readmemb("E:/Programacion/Projects/Hardware/DE0-BPU2/rtl/soc/inst_rom/rom.bin", inst_rom);
    end

    assign o_data = read_buffer;
    

endmodule : inst_rom