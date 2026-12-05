CLASS zcl_mono_demo_no_discount DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_discount.
ENDCLASS.

CLASS zcl_mono_demo_no_discount IMPLEMENTATION.
  METHOD zif_mono_demo_discount~apply.
    result = amount.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~description.
    result = 'No discount'.
  ENDMETHOD.
ENDCLASS.
