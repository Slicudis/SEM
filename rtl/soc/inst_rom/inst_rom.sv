module inst_rom #(
    parameter bit TB_MODE = 0
)(
    input  wire        i_clk,
    input  wire        i_clk_en,
    
    //FROM PMU

    input  wire [2:0]  i_rom_sel,

    //FROM CPU

    input  wire        i_req,
    input  wire [9:0]  i_addr,

    output wire [15:0] o_data
); 

    (*ramstyle = "m9k"*)
    reg [15:0] calc_rom [1023:0];
    reg [15:0] calc_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] tetris_rom [1023:0];
    reg [15:0] tetris_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] snake_rom [1023:0];
    reg [15:0] snake_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] ms_rom [1023:0];
    reg [15:0] ms_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] pi_rom [1023:0];
    reg [15:0] pi_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] dvd_rom [1023:0];
    reg [15:0] dvd_read_buffer;

    (*ramstyle = "m9k"*)
    reg [15:0] maze_rom [1023:0];
    reg [15:0] maze_read_buffer;


    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_req) begin
            calc_read_buffer <= calc_rom[i_addr];
            tetris_read_buffer <= tetris_rom[i_addr];
            snake_read_buffer <= snake_rom[i_addr];
            ms_read_buffer <= ms_rom[i_addr];

            pi_read_buffer <= pi_rom[i_addr];
            dvd_read_buffer <= dvd_rom[i_addr];
            maze_read_buffer <= maze_rom[i_addr];
        end
    end

    initial begin
        if(TB_MODE) begin
            $readmemb("../rtl/soc/inst_rom/rom_files/calc.bin", calc_rom);
            $readmemb("../rtl/soc/inst_rom/rom_files/tetris.bin", tetris_rom);
            $readmemb("../rtl/soc/inst_rom/rom_files/snake.bin", snake_rom);
            $readmemb("../rtl/soc/inst_rom/rom_files/ms.bin", ms_rom);

            $readmemb("../rtl/soc/inst_rom/rom_files/pi.bin", pi_rom);
            $readmemb("../rtl/soc/inst_rom/rom_files/dvd.bin", dvd_rom);
            $readmemb("../rtl/soc/inst_rom/rom_files/maze.bin", maze_rom);
            
        end else begin
            $readmemb("rom_files/calc.bin", calc_rom);
            $readmemb("rom_files/tetris.bin", tetris_rom);
            $readmemb("rom_files/snake.bin", snake_rom);
            $readmemb("rom_files/ms.bin", ms_rom);

            $readmemb("rom_files/pi.bin", pi_rom);
            $readmemb("rom_files/dvd.bin", dvd_rom);
            $readmemb("rom_files/maze.bin", maze_rom);
        end
        
    end

    logic [15:0] selected_data;
    always_comb begin
        case(i_rom_sel)
            3'h1:    selected_data = calc_read_buffer;
            3'h2:    selected_data = tetris_read_buffer;
            3'h3:    selected_data = snake_read_buffer;
            3'h4:    selected_data = ms_read_buffer;
            3'h5:    selected_data = pi_read_buffer;
            3'h6:    selected_data = dvd_read_buffer;
            3'h7:    selected_data = maze_read_buffer;
            default: selected_data = 'x;
        endcase
    end

    assign o_data = selected_data;
    

endmodule : inst_rom