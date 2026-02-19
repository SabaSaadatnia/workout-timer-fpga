// Simple Debouncer + Edge Detector
module button_handler(input clk, input in, output pulse);
    reg [16:0] count;
    reg state, last_state;
    always @(posedge clk) begin
        if (in == state) count <= 0;
        else if (count == 17'd50000) state <= in;
        else count <= count + 1;
        last_state <= state;
    end
    assign pulse = ~state & last_state; // Active-low button press pulse
endmodule

module up_counter #(parameter W = 9)(
    input clk, rst, inc, clear,
    input [W-1:0] limit,
    output reg [W-1:0] q
);
    always @(posedge clk)
        if (rst || clear) q <= 0;
        else if (inc && q < limit) q <= q + 1;
endmodule

// Add your other utility modules (muxes, BCD converters, ROM) here...