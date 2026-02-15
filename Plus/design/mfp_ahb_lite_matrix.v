`include "mfp_ahb_lite.vh"
`include "mfp_ahb_lite_matrix_config.vh"

`include "mfp_ahb_ram_slave.v"
`include "mfp_ahb_port_slave.v"
`include "mfp_ahb_ram_busy.v"

module mfp_ahb_lite_matrix
(
    input         HCLK,
    input         HRESETn,
    input  [31:0] HADDR,
    input  [ 2:0] HBURST,
    input         HMASTLOCK,
    input  [ 3:0] HPROT,
    input  [ 2:0] HSIZE,
    input  [ 1:0] HTRANS,
    input  [31:0] HWDATA,
    input         HWRITE,
    output [31:0] HRDATA,
    output        HREADY,
    output        HRESP,
    input         SI_Endian,


    output [15:0] port0_out,
    output [15:0] port1_out

);

    wire [ 2:0] HSEL;
    wire [ 2:0] HREADYOUT;

    mfp_ahb_lite_decoder decoder (HADDR, HSEL);

    reg  [ 2:0] HSEL_dly;

    always @ (posedge HCLK)
        HSEL_dly <= HSEL;
    wire HREADY_mux;
    assign HREADY = HREADY_mux;
    wire [31:0] HRDATA_0 , HRDATA_1, HRDATA_2;
    wire        HRESP_0  , HRESP_1 , HRESP_2;

    mfp_ahb_ram_slave
    # (
        .ADDR_WIDTH    ( 15    ),
        .INIT_FILENAME ( `MFP_RAM_RESET_INIT_FILENAME )
    )
    ram
    (
        .HCLK       ( HCLK        ),
        .HRESETn    ( HRESETn     ),
        .HADDR      ( HADDR       ),
        .HBURST     ( HBURST      ),
        .HMASTLOCK  ( HMASTLOCK   ),
        .HPROT      ( HPROT       ),
        .HSEL       ( HSEL [0]    ),
        .HSIZE      ( HSIZE       ),
        .HTRANS     ( HTRANS      ),
        .HWDATA     ( HWDATA      ),
        .HWRITE     ( HWRITE      ),
        .HRDATA     ( HRDATA_0    ),
        .HREADY     ( HREADY_mux     ),
        .HREADYOUT  ( HREADYOUT[0]),
        .HRESP      ( HRESP_0     ),
        .SI_Endian  ( SI_Endian   )
    );


    mfp_ahb_ram_busy
    # (
        .ADDR_WIDTH    ( 15    ),
        .INIT_FILENAME ( `MFP_RAM_RESET_INIT_FILENAME )
    )
    rom
    (
        .HCLK       ( HCLK        ),
        .HRESETn    ( HRESETn     ),
        .HADDR      ( HADDR       ),
        .HBURST     ( HBURST      ),
        .HMASTLOCK  ( HMASTLOCK   ),
        .HPROT      ( HPROT       ),
        .HSEL       ( HSEL [1]    ),
        .HSIZE      ( HSIZE       ),
        .HTRANS     ( HTRANS      ),
        .HWDATA     ( HWDATA      ),
        .HWRITE     ( HWRITE      ),
        .HRDATA     ( HRDATA_1    ),
        .HREADY     ( HREADY_mux     ),
        .HREADYOUT  ( HREADYOUT[1]),
        .HRESP      ( HRESP_1     ),
        .SI_Endian  ( SI_Endian   )
    );

    mfp_ahb_port_slave port01
    (
        .HCLK         ( HCLK         ),
        .HRESETn      ( HRESETn      ),
        .HADDR        ( HADDR        ),
        .HBURST       ( HBURST       ),
        .HMASTLOCK    ( HMASTLOCK    ),
        .HPROT        ( HPROT        ),
        .HSEL         ( HSEL [2]     ),
        .HSIZE        ( HSIZE        ),
        .HTRANS       ( HTRANS       ),
        .HWDATA       ( HWDATA       ),
        .HWRITE       ( HWRITE       ),
        .HRDATA       ( HRDATA_2     ),
        .HREADY       ( HREADY_mux       ),
        .HREADYOUT    ( HREADYOUT[2] ),
        .HRESP        ( HRESP_2      ),
        .SI_Endian    ( SI_Endian    ),
        .port0_out    ( port0_out    ),
        .port1_out    ( port1_out    )
    );




    mfp_ahb_lite_response_mux_arm response_mux
    (
        .HSEL     ( HSEL ),
        .HRESETn      ( HRESETn),
        .HCLK         ( HCLK),        

        .HRDATA_0 ( HRDATA_0 ),
        .HRDATA_1 ( HRDATA_1 ),
        .HRDATA_2 ( HRDATA_2 ),


        .HREADYOUT (HREADYOUT),

        .HRESP_0  ( HRESP_0  ),
        .HRESP_1  ( HRESP_1  ),
        .HRESP_2  ( HRESP_2  ),

        .HRDATA   ( HRDATA   ),
        .HRESP    ( HRESP    ),
        .HREADY   ( HREADY_mux )
    );

endmodule

//--------------------------------------------------------------------

module mfp_ahb_lite_decoder
(
    input  [31:0] HADDR,
    output [ 2:0] HSEL
);

    assign HSEL [0] = ( HADDR [31:16] == `RAM_BASE   );
    assign HSEL [1] = ( HADDR [31:16] == `ROM_BASE   );
    assign HSEL [2] = ( HADDR [31:16] == `IO_BASE    );

endmodule

// //--------------------------------------------------------------------

// module mfp_ahb_lite_response_mux
// (
//     input      [ 2:0] HSEL,
  
//     input      [31:0] HRDATA_0,
//     input      [31:0] HRDATA_1,
//     input      [31:0] HRDATA_2,
 

//     input      [ 2:0] HREADYOUT,

               
//     input             HRESP_0,
//     input             HRESP_1,
//     input             HRESP_2,


//     output reg [31:0] HRDATA,
//     output reg        HRESP,
//     output HREADY   

// );
//      reg READY;

                  

//     always @*
//         casez (HSEL)
// 	        4'b??1:   begin  HRDATA = HRDATA_0; HRESP = HRESP_0; READY =  HREADYOUT[0]; end
// 	        4'b?10:   begin  HRDATA = HRDATA_1; HRESP = HRESP_1;  READY =  HREADYOUT[1];end
// 	        4'b100:   begin  HRDATA = HRDATA_2; HRESP = HRESP_2;  READY =  HREADYOUT[2];end
// 	        default:   begin HRDATA = HRDATA_1; HRESP = HRESP_1;  READY =  HREADYOUT[1];end
//         endcase

//         assign HREADY = READY ;


// endmodule



module mfp_ahb_lite_response_mux_arm #(parameter DW=16)
(
    input      [ 2:0] HSEL,
    input             HRESETn,
    input             HCLK, 
    input      [31:0] HRDATA_0,
    input      [31:0] HRDATA_1,
    input      [31:0] HRDATA_2,
 

    input      [ 2:0] HREADYOUT,

               
    input             HRESP_0,
    input             HRESP_1,
    input             HRESP_2,


    output reg [31:0] HRDATA,
    output reg        HRESP,
    output HREADY   

);
 wire          mux_hready;   // multiplexed HREADY signal
  reg     [2:0] reg_hsel;     // Register selection control
  wire    [2:0] nxt_hsel_reg; // next state for nxt_hsel_reg

  assign  nxt_hsel_reg[0] = HSEL[0];
  assign  nxt_hsel_reg[1] = HSEL[1];
  assign  nxt_hsel_reg[2] = HSEL[2] ;
  
  // Registering MuxCtrl
  always @(posedge HCLK or negedge HRESETn)
  begin
   if (~HRESETn)
     reg_hsel <= '0;
   else if (HREADY) // advance pipeline if HREADY is 1
     reg_hsel <= nxt_hsel_reg;
  end

  assign mux_hready =
           ((~reg_hsel[0]) | HREADYOUT[0]) &
           ((~reg_hsel[1]) | HREADYOUT[1]) &
           ((~reg_hsel[2]) | HREADYOUT[2]) ;

  assign HREADY = mux_hready; // Connect to top level

  assign HRDATA =
           ({DW{reg_hsel[0]}} & HRDATA_0) |
           ({DW{reg_hsel[1]}} & HRDATA_1) |
           ({DW{reg_hsel[2]}} & HRDATA_2)  ;

  assign HRESP =
           (reg_hsel[0] & HRESP_0 ) |
           (reg_hsel[1] & HRESP_1 ) |
           (reg_hsel[2] & HRESP_2 )  ;


endmodule
