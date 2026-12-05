CLASS zcl_mono_demo_percent_discount DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_discount.
    METHODS constructor
      IMPORTING
        percent TYPE zif_mono_demo_discount=>ty_amount.
  PRIVATE SECTION.
    DATA percent TYPE zif_mono_demo_discount=>ty_amount.
ENDCLASS.

CLASS zcl_mono_demo_percent_discount IMPLEMENTATION.
  METHOD constructor.
    me->percent = percent.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~apply.
    result = amount - amount * percent / 100.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~description.
    result = |{ percent }% off|.
  ENDMETHOD.
ENDCLASS.
