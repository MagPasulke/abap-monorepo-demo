CLASS ltcl_calculator DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_mono_demo_calculator.
    METHODS setup.
    METHODS adds FOR TESTING.
    METHODS divides FOR TESTING RAISING cx_static_check.
    METHODS rejects_division_by_zero FOR TESTING.
ENDCLASS.

CLASS ltcl_calculator IMPLEMENTATION.
  METHOD setup.
    cut = NEW zcl_mono_demo_calculator( ).
  ENDMETHOD.

  METHOD adds.
    cl_abap_unit_assert=>assert_equals( exp = 5 act = cut->add( a = 2 b = 3 ) ).
  ENDMETHOD.

  METHOD divides.
    cl_abap_unit_assert=>assert_equals( exp = '2.5' act = cut->divide( a = 10 b = 4 ) ).
  ENDMETHOD.

  METHOD rejects_division_by_zero.
    TRY.
        cut->divide( a = 1 b = 0 ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_div_by_zero.
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
