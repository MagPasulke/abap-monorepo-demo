CLASS ltcl_rectangle DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS calculates_area FOR TESTING.
    METHODS calculates_perimeter FOR TESTING.
ENDCLASS.

CLASS ltcl_rectangle IMPLEMENTATION.
  METHOD calculates_area.
    DATA(shape) = CAST zif_mono_demo_shape( NEW zcl_mono_demo_rectangle( width = 3 height = 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 12 act = shape->area( ) ).
  ENDMETHOD.

  METHOD calculates_perimeter.
    DATA(shape) = CAST zif_mono_demo_shape( NEW zcl_mono_demo_rectangle( width = 3 height = 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 14 act = shape->perimeter( ) ).
  ENDMETHOD.
ENDCLASS.
