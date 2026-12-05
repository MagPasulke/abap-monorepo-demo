CLASS zcl_mono_demo_calculator DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_calculator.
ENDCLASS.

CLASS zcl_mono_demo_calculator IMPLEMENTATION.
  METHOD zif_mono_demo_calculator~add.
    result = a.
    ADD b TO result.
  ENDMETHOD.

  METHOD zif_mono_demo_calculator~subtract.
    result = a - b.
  ENDMETHOD.

  METHOD zif_mono_demo_calculator~multiply.
    result = a * b.
  ENDMETHOD.

  METHOD zif_mono_demo_calculator~divide.
    IF b = 0.
      RAISE EXCEPTION NEW zcx_mono_demo_div_by_zero( ).
    ENDIF.
    result = a / b.
  ENDMETHOD.
ENDCLASS.
