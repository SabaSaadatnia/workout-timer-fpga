module workout_fsm #(
    parameter WORK_SECS = 45,
    parameter REST_SECS = 15,
    parameter CLK_HZ = 40000000
)(
    input  wire       clk, rst,
    input  wire       start_pulse, skip_pulse, tick_1hz,
    input  wire [8:0] total_rounds,
    output wire [7:0] secs_left,
    output wire [8:0] round_idx,
    output reg        beep_start, beep_final,
    output wire [1:0] state_out
);
    localparam S_IDLE = 2'd0, S_WORK = 2'd1, S_REST = 2'd2, S_FIN = 2'd3;
    reg [1:0] state;
    assign state_out = state;

    // Counters
    reg  dc_load, dc_en, round_inc, round_clr;
    reg  [7:0] dc_val;
    wire dc_tc;
    down_counter #(8) timer(.clk(clk), .rst(rst), .load(dc_load), .load_val(dc_val), .en(dc_en), .tick_1hz(tick_1hz), .q(secs_left), .tc(dc_tc));
    up_counter   #(9) rounds(.clk(clk), .rst(rst), .inc(round_inc), .clear(round_clr), .limit(total_rounds), .q(round_idx));

    always @(posedge clk) begin
        if (rst) begin
            state <= S_IDLE; 
            {dc_load, round_clr} <= 2'b11;
        end else begin
            {beep_start, beep_final, dc_load, dc_en, round_inc, round_clr} <= 6'b0;
            case(state)
                S_IDLE: if (start_pulse && total_rounds > 0) begin
                    dc_val <= WORK_SECS[7:0]; dc_load <= 1; state <= S_WORK; beep_start <= 1;
                end
                S_WORK: begin
                    dc_en <= 1;
                    if (dc_tc || skip_pulse) begin
                        if (round_idx == total_rounds - 1) begin
                            round_inc <= 1; state <= S_FIN; beep_final <= 1;
                        end else if (skip_pulse) begin
                            round_inc <= 1; dc_val <= WORK_SECS[7:0]; dc_load <= 1; beep_start <= 1;
                        end else begin
                            dc_val <= REST_SECS[7:0]; dc_load <= 1; state <= S_REST; beep_start <= 1;
                        end
                    end
                end
                S_REST: begin
                    dc_en <= 1;
                    if (dc_tc || skip_pulse) begin
                        round_inc <= 1; dc_val <= WORK_SECS[7:0]; dc_load <= 1; state <= S_WORK; beep_start <= 1;
                    end
                end
                S_FIN: begin state <= S_IDLE; round_clr <= 1; end
            endcase
        end
    end
endmodule