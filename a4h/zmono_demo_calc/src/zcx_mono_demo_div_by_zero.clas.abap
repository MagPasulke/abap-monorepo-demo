CLASS zcx_mono_demo_div_by_zero DEFINITION PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS get_text REDEFINITION.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcx_mono_demo_div_by_zero IMPLEMENTATION.
  METHOD get_text.
    result = 'Division by zero'.
  ENDMETHOD.
ENDCLASS.
