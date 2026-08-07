module mmio_manager(
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,
    
    input  wire       i_req,
    input  wire       i_rw,
    input  wire [7:0] i_addr,
    input  wire [7:0] i_data,

    output wire [7:0] o_data,

    output wire       o_pmu_req,
    output wire       o_pmu_rw,
    output wire [3:0] o_pmu_opcode,
    output wire [7:0] o_pmu_wdata,

    input  wire       i_pmu_busy,
    input  wire [7:0] i_pmu_data,

    output wire       o_rst_busy

);

    //* === MMIO DECODER ===

    wire uses_ram = (i_addr[7:4] != 4'b1111);
    wire uses_rng = (i_addr == 254);
    wire uses_pmu = !uses_ram && !uses_rng;

    reg [1:0] mmio_mux_sel;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && !i_pmu_busy) begin
            mmio_mux_sel <= uses_ram ? 2'b00 : (uses_rng ? 2'b01 : 2'b10);
        end
    end

    assign o_data = (
        (mmio_mux_sel[1]) ? 
        i_pmu_data :
        (mmio_mux_sel[0] ? rng_state : dmem_buffer)
    );

    //* === MEMORY UNIT ===

    reg       mem_rst_mode;
    reg [7:0] mem_rst_ptr;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            mem_rst_mode <= 1;
            mem_rst_ptr <= 0;
        end else if(i_clk_en) begin
            if(mem_rst_mode) mem_rst_ptr <= mem_rst_ptr + 1;
            if(mem_rst_ptr == 8'hff) mem_rst_mode <= 0;
        end
    end

    assign o_rst_busy = mem_rst_mode;

    (*ramstyle = "m9k"*)
    reg [7:0] dmem [255:0];
    reg [7:0] dmem_buffer;

    always_ff @(posedge i_clk) begin
        if(i_clk_en) begin
            if((i_req && uses_ram) || mem_rst_mode) begin
                dmem_buffer <= dmem[i_addr];
                if(i_rw || mem_rst_mode) begin
                    dmem[mem_rst_mode ? mem_rst_ptr : i_addr] <= mem_rst_mode ? 0 : i_data;
                end
            end
        end
    end

    //* === RNG UNIT ===

    localparam RNG_SEED = 31;

    reg [3:0] random_trigger_cntr;
    reg [7:0] rng_state;

    wire random_trigger = random_trigger_cntr == rng_state[3:0];

    logic [7:0] rng_next_state;
    always_comb begin
        rng_next_state = rng_state;
        rng_next_state ^= rng_next_state << 7;
        rng_next_state ^= rng_next_state >> 5;
        rng_next_state ^= rng_next_state << 3;
    end

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            rng_state <= RNG_SEED[7:0];
        end else if(i_clk_en && i_req /*&& ((i_req && uses_rng) || random_trigger)*/) begin
            rng_state <= rng_next_state;
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_clk_en) begin
            if(((i_req && uses_rng) || random_trigger)) begin
                random_trigger_cntr <= rng_state[3:0];
            end else begin
                random_trigger_cntr <= random_trigger_cntr + 1;
            end
        end
    end

    //* === PERIFERALS MANAGEMENT UNIT INTERFACE ===

    assign o_pmu_req = uses_pmu && i_req && i_clk_en;
    assign o_pmu_rw = i_rw;
    assign o_pmu_opcode = i_addr[3:0];
    assign o_pmu_wdata = i_data;

endmodule : mmio_manager
