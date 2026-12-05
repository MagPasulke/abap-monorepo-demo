CLASS zcl_mono_demo_clock DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_clock.
    METHODS constructor
      IMPORTING
        fixed_date TYPE d OPTIONAL.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA fixed_date TYPE d.
ENDCLASS.

CLASS zcl_mono_demo_clock IMPLEMENTATION.
  METHOD constructor.
    me->fixed_date = fixed_date.
  ENDMETHOD.

  METHOD zif_mono_demo_clock~today.
    result = COND #( WHEN fixed_date IS NOT INITIAL THEN fixed_date ELSE cl_abap_context_info=>get_system_date( ) ).
  ENDMETHOD.

  METHOD zif_mono_demo_clock~now.
    GET TIME STAMP FIELD result.
  ENDMETHOD.
ENDCLASS.

