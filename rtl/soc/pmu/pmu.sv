module pmu #(
    parameter     UART_BAUDRATE = 9600,
    parameter     CLOCK_FREQ = 100_000_000,
    parameter bit DEBUG_MODE = 0
)(
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,

    //MMIO interface

    input  wire       i_req,
    input  wire       i_rw,
    input  wire [3:0] i_opcode,
    input  wire [7:0] i_wdata,

    output wire       o_busy,
    output wire [7:0] o_data,

    //Global interface

    output wire       o_global_rst,
    output wire [2:0] o_rom_sel,

    //UART interface

    input  wire       i_uart_rx,
    output wire       o_uart_tx

);

    localparam START_TEXT_SIZE = 274;
    localparam ROM_PTRWIDTH = $clog2(START_TEXT_SIZE + 1);
    

    logic [7:0] start_tex_rom [START_TEXT_SIZE-1:0];
    reg [7:0] text_rom_buffer;
    initial begin
        if(DEBUG_MODE) begin
            $readmemh("../rtl/soc/pmu/firmware_text/start_text.hex", start_tex_rom);
        end else begin
            $readmemh("firmware_text/start_text.hex", start_tex_rom);
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_clk_en && !uart_trans_o_send_busy) begin
            text_rom_buffer <= start_tex_rom[text_rom_ptr];
        end
    end

    reg [ROM_PTRWIDTH-1:0] text_rom_ptr;
    
    typedef enum logic [1:0]{
        SETUP,
        WAIT_FOR_INPUT,
        EXE
    } pmu_fsm_t;

    reg [1:0] pmu_fsm;
    reg [2:0] selected_program;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            pmu_fsm <= SETUP;
            text_rom_ptr <= 0;
        end else if(i_clk_en) begin
            case(pmu_fsm)
                SETUP: begin
                    if(!uart_trans_o_send_busy) text_rom_ptr <= text_rom_ptr + 1;
                    if(text_rom_ptr == (START_TEXT_SIZE + 1)) pmu_fsm <= WAIT_FOR_INPUT;
                    end
                WAIT_FOR_INPUT: begin
                    if(data_rdy_notif && (raw_received_byte >= "1") && (raw_received_byte <= "7")) begin
                        selected_program <= raw_received_byte[2:0];
                        pmu_fsm <= EXE;
                    end
                end
                default: /**/;
            endcase
        end
    end

    wire [7:0] decoded_controller;

    wire       data_rdy_notif;
    wire [7:0] raw_received_byte;

    controller_driver #(
        .UART_BAUDRATE (UART_BAUDRATE),
        .CLOCK_FREQ    (CLOCK_FREQ)
    ) controller_driver (
        .i_clk                (i_clk),
        .i_clk_en             (i_clk_en),
        .i_sync_rst           (i_sync_rst),
        .i_controller_type    ((o_rom_sel == 1)),
        .i_req                (i_req && req_tgt[0]),
        .o_decoded_controller (decoded_controller),
        .o_data_rdy_notif     (data_rdy_notif),
        .o_raw_byte           (raw_received_byte),
        .i_uart_rx            (i_uart_rx)
    );

    wire pixel_data;
    
    wire       uart_trans_o_send_busy;
    wire       uart_trans_i_send_req = (vdc_o_uart_send_req || ((pmu_fsm == SETUP) && !uart_trans_o_send_busy)) && !(pmu_fsm == WAIT_FOR_INPUT);
    wire [7:0] uart_trans_i_send_data = (pmu_fsm == SETUP) ? text_rom_buffer : vdc_o_uart_send_data;

    wire vdc_i_req = i_req && (i_opcode != 4'hf) && (i_rw ^^ (i_opcode == 4'h4));

    wire       vdc_o_busy;
    wire       vdc_o_uart_send_req;
    wire [7:0] vdc_o_uart_send_data;

    vdc #(
        .DEBUG_MODE(DEBUG_MODE)
    ) vdc_instance (
        .i_clk            (i_clk),
        .i_clk_en         (i_clk_en),
        .i_sync_rst       (i_sync_rst),
        .o_busy           (vdc_o_busy),
        .i_req            (vdc_i_req),
        .i_opcode         (i_opcode),
        .i_wdata          (i_wdata),
        .o_pixel_data     (pixel_data),
        .i_uart_busy      (uart_trans_o_send_busy),
        .o_uart_send_req  (vdc_o_uart_send_req),
        .o_uart_send_data (vdc_o_uart_send_data)
    );

    uart_transmitter #(
        .CLK_FREQ  (CLOCK_FREQ),
        .BAUD_RATE (UART_BAUDRATE)
    ) uart_transmitter (
        .i_clk       (i_clk),
        .i_clk_en    (i_clk_en),
        .i_sync_rst  (i_sync_rst),
        .o_send_busy (uart_trans_o_send_busy),
        .i_send_req  (uart_trans_i_send_req),
        .i_send_data (uart_trans_i_send_data),
        .o_uart_tx   (o_uart_tx)
    );

    reg [1:0] req_tgt;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_req && !o_busy) begin
            req_tgt[0] <= (i_opcode == 4'hf); //Uses controller
            req_tgt[1] <= (i_opcode == 4'h4); //Uses load-pixel
        end
    end

    assign o_data = req_tgt[0] ? decoded_controller : {7'h0, pixel_data && req_tgt[1]};
    assign o_busy = vdc_o_busy || (pmu_fsm != EXE);

    assign o_global_rst = data_rdy_notif && ((raw_received_byte == "r") || (raw_received_byte == "R")); 
    assign o_rom_sel = selected_program;

    //* Stuff that doesn't get synthesized

    logic debug_illegal_req;

    always_comb begin
        debug_illegal_req = 0;
        if(i_req) begin
            if(i_rw) begin
                if(i_opcode == 4'h4) debug_illegal_req = 1;
                if(i_opcode == 4'hf) debug_illegal_req = 1;
            end else begin
                debug_illegal_req = 1;
                if(i_opcode == 4'h4) debug_illegal_req = 0;
                if(i_opcode == 4'hf) debug_illegal_req = 0;
            end
        end
    end

endmodule : pmu
