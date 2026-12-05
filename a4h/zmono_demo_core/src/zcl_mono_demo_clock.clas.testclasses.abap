CLASS ltcl_clock DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS returns_fixed_date FOR TESTING.
    METHODS returns_system_date FOR TESTING.
    METHODS returns_timestamp FOR TESTING.
ENDCLASS.

CLASS ltcl_clock IMPLEMENTATION.
  METHOD returns_fixed_date.
    DATA(clock) = CAST zif_mono_demo_clock( NEW zcl_mono_demo_clock( '20261224' ) ).
    cl_abap_unit_assert=>assert_equals( exp = '20261224' act = clock->today( ) ).
  ENDMETHOD.

  METHOD returns_system_date.
    DATA(clock) = CAST zif_mono_demo_clock( NEW zcl_mono_demo_clock( ) ).
    cl_abap_unit_assert=>assert_equals( exp = cl_abap_context_info=>get_system_date( ) act = clock->today( ) ).
  ENDMETHOD.

  METHOD returns_timestamp.
    DATA(clock) = CAST zif_mono_demo_clock( NEW zcl_mono_demo_clock( ) ).
    cl_abap_unit_assert=>assert_not_initial( clock->now( ) ).
  ENDMETHOD.
ENDCLASS.
