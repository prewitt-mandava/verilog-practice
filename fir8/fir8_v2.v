module fir8_v2 #(parameter TAPS = 8,
    parameter BIT_WIDTH = 8
    )(
    input clk,
    input rst_n,
    input en,
    input signed [BIT_WIDTH-1:0] x_in,
    output signed [18:0] out
);
    integer i;
    reg signed [BIT_WIDTH-1:0] shift_reg [0:TAPS-1];
    wire signed [BIT_WIDTH-1:0] h[0:TAPS-1];
    (* use_dsp = "yes" *) reg signed [15:0] prod [0:TAPS-1];
    reg signed [16:0] sum_lvl1 [0:3];
    reg signed [17:0] sum_lvl2 [0:1];
    reg signed [18:0] acc;
 
    assign h[0] = -8'sd3;
    assign h[1] = 8'sd5;
    assign h[2] = 8'sd29;
    assign h[3] = 8'sd64;
    assign h[4] = 8'sd64;
    assign h[5] = 8'sd29;
    assign h[6] = 8'sd5;
    assign h[7] = -8'sd3;
 
 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i<TAPS; i = i+1) begin
                shift_reg[i] <= 8'b0;
            end
        end else begin
            if (en) begin
                shift_reg[0] <= x_in;
                for (i = 1; i<TAPS; i = i+1) begin
                    shift_reg[i] <= shift_reg[i-1];
                end
            end
        end
    end
 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i<TAPS; i = i+1) begin
                prod[i] <= 16'b0;
            end
        end else begin
            if (en) begin
                for (i = 0; i<TAPS; i = i+1) begin
                    prod[i] <= shift_reg[i] * h[i];
                end
            end
        end
    end
 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum_lvl1[0] <= 17'b0;
            sum_lvl1[1] <= 17'b0;
            sum_lvl1[2] <= 17'b0;
            sum_lvl1[3] <= 17'b0;
        end else begin
            if (en) begin
                sum_lvl1[0] <= prod[0] + prod[1];
                sum_lvl1[1] <= prod[2] + prod[3];
                sum_lvl1[2] <= prod[4] + prod[5];
                sum_lvl1[3] <= prod[6] + prod[7];
            end
        end
    end
 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum_lvl2[0] <= 18'b0;
            sum_lvl2[1] <= 18'b0;
        end else begin
            if (en) begin
                sum_lvl2[0] <= sum_lvl1[0] + sum_lvl1[1];
                sum_lvl2[1] <= sum_lvl1[2] + sum_lvl1[3];
            end
        end
    end
 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc <= 19'b0;
        end else begin
            if (en) begin
                acc <= sum_lvl2[0] + sum_lvl2[1];
            end
        end
    end
 
    assign out = acc;

endmodule