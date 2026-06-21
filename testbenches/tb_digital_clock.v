`timescale 1ns / 1ps

module tb_digital_clock;

    // Inputs
    reg clk;
    reg rst;
    reg alarm_en;
    reg [4:0] alarm_hr;
    reg [5:0] alarm_min;

    // Outputs
    wire [5:0] sec_out;
    wire [5:0] min_out;
    wire [4:0] hr_out;
    wire alarm_trigger;

    // Tracking variable
    reg [5:0] prev_sec;

    // Instantiate Top Module
    // Overriding CLK_FREQ to 10 for instant simulation
    digital_clock_top #(.CLK_FREQ(10)) uut (
        .clk(clk), .rst(rst),
        .alarm_en(alarm_en),
        .alarm_hr(alarm_hr), .alarm_min(alarm_min),
        .sec_out(sec_out), .min_out(min_out), .hr_out(hr_out),
        .alarm_trigger(alarm_trigger)
    );

    // Clock Generation (10ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveforms/clock_sim.vcd");
        $dumpvars(0, tb_digital_clock);

        // SYSTEM BOOT (T=0)
        clk = 0; 
        rst = 1; 
        alarm_en = 0;
        alarm_hr = 5'd0; 
        alarm_min = 6'd2; // Set alarm for 00:02:00
        prev_sec = 6'd60;

        #100;
        // RELEASE RESET & ENABLE ALARM
        rst = 0;
        alarm_en = 1;
        
        // Wait until 00:02:05 (125 seconds = 125000 ns at CLK_FREQ=10)
        // Note: 1 sec = 100ns in this scaled simulation.
        #12500; 
        
        // USER TURNS OFF ALARM MANUALLY AT 00:02:05
        alarm_en = 0;
        
        // Wait 2 more seconds to prove it turned off
        #200;
        
        $display("\n[SYSTEM] Powering Down. Simulation Complete.\n");
        $finish;
    end

    // --- ASCII TERMINAL UI DASHBOARD ---
    // This block filters the printouts so it ONLY displays the crucial moments.
    always @(sec_out) begin
        if (sec_out != prev_sec) begin
            // ONLY PRINT AT THESE EXACT MOMENTS:
            if ( (min_out == 0 && sec_out == 0)  || // Boot
                 (min_out == 1 && sec_out == 59) || // 1 second before trigger
                 (min_out == 2 && sec_out == 0)  || // Exact moment of trigger
                 (min_out == 2 && sec_out == 5) )   // Moment user disables alarm
            begin
                $display("\n==========================================");
                $display("|       VLSI DIGITAL CLOCK SYSTEM        |");
                $display("==========================================");
                $display("|  CURRENT TIME  :  %02d:%02d:%02d             |", hr_out, min_out, sec_out);
                $display("|  ALARM TARGET  :  %02d:%02d:00             |", alarm_hr, alarm_min);
                
                if (alarm_en)
                    $display("|  ALARM STATUS  :  [ ENABLED ]          |");
                else
                    $display("|  ALARM STATUS  :  [ DISABLED ]         |");

                if (alarm_trigger) begin
                    $display("------------------------------------------");
                    $display("|  *** ALARM TRIGGERED! MATCH FOUND *** |");
                    $display("|  *** RINGING...                   *** |");
                    $display("==========================================");
                end else begin
                    $display("==========================================");
                end
            end
            
            prev_sec = sec_out;
        end
    end

endmodule