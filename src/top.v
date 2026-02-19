module workout_system #(
    parameter CLK_HZ    = 40000000,
    parameter WORK_SECS = 45,
    parameter REST_SECS = 15
)(
    input  wire       clk,
    input  wire       rst,   // Active-Low
    input  wire       start,
    input  wire       skip,
    input  wire [2:0] W,
    input  wire [1:0] Cal,
    input  wire [1:0] MET,
    input  wire       G,
    output wire [7:0] seg_data,
    output wire [4:0] seg_sel,
    output wire       buzz,
    output wire       LCD_RS, LCD_E, LCD_RW,
    output wire [7:0] LCD_D
);
    // Active-High internal reset
    wire rst_n = ~rst;

    // --- Round Calculation (T) ---
    wire [8:0] T;
    CalculateT_Struct u_calc_t(.Cal(Cal), .W(W), .G(G), .MET(MET), .T(T));

    // --- Input Conditioning ---
    wire start_p, skip_p;
    button_handler bh_start(.clk(clk), .in(start), .pulse(start_p));
    button_handler bh_skip(.clk(clk), .in(skip), .pulse(skip_p));

    // --- Timebase (1Hz) ---
    wire tick_1hz;
    clock_tick_gen #(.TARGET_HZ(1)) u_tick(.clk(clk), .tick(tick_1hz));

    // --- Central Control (FSM) ---
    wire [7:0] secs_left;
    wire [8:0] round_idx;
    wire [1:0] state_code;
    wire beep_start, beep_final;

    workout_fsm #(.WORK_SECS(WORK_SECS), .REST_SECS(REST_SECS), .CLK_HZ(CLK_HZ)) u_fsm (
        .clk(clk), .rst(rst_n), .start_pulse(start_p), .skip_pulse(skip_p),
        .tick_1hz(tick_1hz), .total_rounds(T), .secs_left(secs_left),
        .round_idx(round_idx), .beep_start(beep_start), .beep_final(beep_final), .state_out(state_code)
    );

    // --- Display & Audio Out ---
    display_manager u_disp (
        .clk(clk), .rst(rst_n), .state_code(state_code), .round_idx(round_idx),
        .secs_left(secs_left), .T(T), .W(W), .Cal(Cal), .MET(MET), .G(G),
        .seg_data(seg_data), .seg_sel(seg_sel), .LCD_RS(LCD_RS), .LCD_E(LCD_E),
        .LCD_RW(LCD_RW), .LCD_D(LCD_D)
    );

    audio_manager #(.CLK_HZ(CLK_HZ)) u_audio (
        .clk(clk), .rst(rst_n), .beep_start(beep_start), .beep_final(beep_final), .buzz(buzz)
    );

endmodule