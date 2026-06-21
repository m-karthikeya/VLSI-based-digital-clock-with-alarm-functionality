`timescale 1ns / 1ps

// 1. Clock Divider
module clk_divider #(parameter DIV_VALUE = 50000000) (
    input clk_in,
    input rst,
    output reg clk_1hz
);
    reg [31:0] count;
    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            count <= 0;
            clk_1hz <= 0;
        end else if (count >= (DIV_VALUE / 2) - 1) begin
            count <= 0;
            clk_1hz <= ~clk_1hz;
        end else begin
            count <= count + 1;
        end
    end
endmodule

// 2. Time Counter (Seconds, Minutes, Hours)
module time_counter (
    input clk_1hz,
    input rst,
    output reg [5:0] sec,
    output reg [5:0] min,
    output reg [4:0] hr
);
    always @(posedge clk_1hz or posedge rst) begin
        if (rst) begin
            sec <= 0; min <= 0; hr <= 0;
        end else begin
            if (sec == 59) begin
                sec <= 0;
                if (min == 59) begin
                    min <= 0;
                    if (hr == 23) hr <= 0;
                    else hr <= hr + 1;
                end else begin
                    min <= min + 1;
                end
            end else begin
                sec <= sec + 1;
            end
        end
    end
endmodule

// 3. Alarm Comparator
module alarm_logic (
    input alarm_en,
    input [4:0] curr_hr,
    input [5:0] curr_min,
    input [4:0] alarm_hr,
    input [5:0] alarm_min,
    output alarm_trigger
);
    assign alarm_trigger = (alarm_en && (curr_hr == alarm_hr) && (curr_min == alarm_min)) ? 1'b1 : 1'b0;
endmodule

// 4. TOP MODULE
module digital_clock_top #(parameter CLK_FREQ = 50000000) (
    input clk,
    input rst,
    input alarm_en,
    input [4:0] alarm_hr,
    input [5:0] alarm_min,
    output [5:0] sec_out,
    output [5:0] min_out,
    output [4:0] hr_out,
    output alarm_trigger
);
    wire clk_1hz;

    clk_divider #(.DIV_VALUE(CLK_FREQ)) div_inst (
        .clk_in(clk), .rst(rst), .clk_1hz(clk_1hz)
    );

    time_counter time_inst (
        .clk_1hz(clk_1hz), .rst(rst),
        .sec(sec_out), .min(min_out), .hr(hr_out)
    );

    alarm_logic alarm_inst (
        .alarm_en(alarm_en),
        .curr_hr(hr_out), .curr_min(min_out),
        .alarm_hr(alarm_hr), .alarm_min(alarm_min),
        .alarm_trigger(alarm_trigger)
    );
endmodule