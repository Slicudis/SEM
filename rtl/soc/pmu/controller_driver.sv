module controller_driver #(
    parameter UART_BAUDRATE = 9600,
    parameter CLOCK_FREQ = 100000000
)(
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,
    
    //User PMU interface
    input  wire       i_controller_type,
    input  wire       i_req,
    output wire [7:0] o_decoded_controller,

    //Special PMU interface
    output wire       o_data_rdy_notif,
    output wire [7:0] o_raw_byte,
    
    //UART interface
    input  wire       i_uart_rx
);

    wire rec_data_rdy_notif;
    wire [7:0] rec_data;

    uart_receiver #(
        .CLK_FREQ   (CLOCK_FREQ),
        .BAUD_RATE  (UART_BAUDRATE),
        .SAMPLE_EXP (2)
    ) uart_receiver_instance (
        .i_clk            (i_clk),
        .i_clk_en         (i_clk_en),
        .i_sync_rst       (i_sync_rst),
        .o_data_rdy_notif (rec_data_rdy_notif),
        .o_data           (rec_data),
        .i_uart_rx        (i_uart_rx)
    );

    /*
    How it works: To emulate the controller used by the BatPU2,
    WASD RT are used as a replacement to the normal buttons. These
    chars are received through UART. The char stays in place until
    either it gets replaced or until N cycles have passed. That char will
    pass through a decoder to get a 1-hot output.

    N's value is the amount of cycles needed to complete a BAUD cycle.
    */

    //AUTO-RESET TIMER
    localparam ARSTTIMERWIDTH = $bits(ARSTTIMERTHRESHOLD);
    localparam ARSTTIMERTHRESHOLD = ((CLOCK_FREQ/UART_BAUDRATE)*10*34*34*2)-1;
    
    //I forgot why I had chosen this threshold, but it works. DO NOT TOUCH.

    reg [ARSTTIMERWIDTH-1:0] auto_rst_timer;
    wire auto_rst_timer_thit = auto_rst_timer == ARSTTIMERWIDTH'(ARSTTIMERTHRESHOLD);
    
    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            auto_rst_timer <= 0;
        end else if(i_clk_en) begin
            if(rec_data_rdy_notif) begin
                auto_rst_timer <= 0;
            end else begin
                auto_rst_timer <= auto_rst_timer_thit ? 0 : (auto_rst_timer + 1);
            end
        end
    end

    reg [7:0] rec_data_buffer;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            rec_data_buffer <= 0;
        end else if(i_clk_en) begin
            if(rec_data_rdy_notif) begin
                rec_data_buffer <= rec_data;
            end else if(i_controller_type ? auto_rst_timer_thit : i_req) begin
                rec_data_buffer <= 0;
            end
        end
    end

    logic [7:0] decoded_controller;

    /*
    [7] - Start
    [6] - Select
    [5] - A button
    [4] - B button
    [3] - Up button pressed
    [2] - Right button pressed
    [1] - Down button pressed
    [0] - Left button pressed 
    */

    always_comb begin
        case(rec_data_buffer)
            "a", "A": decoded_controller = 8'b00000001; //LEFT
            "s", "S": decoded_controller = 8'b00000010; //DOWN
            "d", "D": decoded_controller = 8'b00000100; //RIGHT
            "w", "W": decoded_controller = 8'b00001000; //UP
            "j", "J": decoded_controller = 8'b00010000; //A
            "k", "K": decoded_controller = 8'b00100000; //B
            "y", "Y": decoded_controller = 8'b01000000; //START
            "t", "T": decoded_controller = 8'b10000000; //SELECT
            default:  decoded_controller = 8'h0;
        endcase
    end

    assign o_decoded_controller = decoded_controller;
    assign o_data_rdy_notif = rec_data_rdy_notif;
    assign o_raw_byte = rec_data;

endmodule : controller_driver
