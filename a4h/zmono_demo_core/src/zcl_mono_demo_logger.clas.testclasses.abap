CLASS ltcl_logger DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS collects_messages_in_order FOR TESTING.
ENDCLASS.

CLASS ltcl_logger IMPLEMENTATION.
  METHOD collects_messages_in_order.
    DATA(logger) = CAST zif_mono_demo_logger( NEW zcl_mono_demo_logger( ) ).
    logger->info( `first` ).
    logger->info( `second` ).
    DATA(messages) = logger->messages( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( messages ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*second' act = messages[ 2 ] ).
  ENDMETHOD.
ENDCLASS.
