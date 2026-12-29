`timescale 1ns/1ns

module sync_tb3;

  // Parameters
  parameter DEPTH = 8;
  parameter WIDTH = 32;

  // Signals
  reg clk = 0;
  reg rstN;
  reg wrEn;
  reg rdEn;
  reg [WIDTH-1:0] dataIn;
  wire [WIDTH-1:0] dataOut;
  wire empty;
  wire full;

  integer i;

  // Instantiate the FIFO
  FIFO_Sync #(
    .FIFO_DEPTH(DEPTH),
    .DATA_WIDTH(WIDTH)
  ) dut (
    .clk(clk),
    .rst_n(rstN),
    .cs(1'b1),
    .wr_en(wrEn),
    .rd_en(rdEn),
    .data_in(dataIn),
    .data_out(dataOut),
    .empty(empty),
    .full(full)
  );

  // Clock generation: 10ns period
  always #5 clk = ~clk;

  // Write task
  task writeData(input [WIDTH-1:0] d);
    begin
      @(posedge clk);
      wrEn = 1;
      dataIn = d;
      @(posedge clk);
      wrEn = 0;
    end
  endtask

  // Read task
  task readData;
    begin
      @(posedge clk);
      rdEn = 1;
      @(posedge clk);
      rdEn = 0;
    end
  endtask

  // Stimulus
  initial begin
    // Initial reset
    rstN = 0;
    wrEn = 0;
    rdEn = 0;
    #2;
    @(posedge clk);
    rstN = 1;

    // ---------------------------------------------------------
    // TEST CASE 3: Over-read the FIFO
    // Purpose: Write fewer elements, then try reading more
    // Expected: FIFO should show 'empty' after valid reads
    // ---------------------------------------------------------

    // Write only 3 values
    for (i = 0; i < 3; i = i + 1) begin
      writeData(200 + i);
    end

    // Attempt to read 6 times
    for (i = 0; i < 6; i = i + 1) begin
      readData();
    end

    #40 $finish;
  end

  // Waveform dump
  initial begin
    $dumpfile("sync_tb3.vcd");
    $dumpvars;
  end

endmodule
