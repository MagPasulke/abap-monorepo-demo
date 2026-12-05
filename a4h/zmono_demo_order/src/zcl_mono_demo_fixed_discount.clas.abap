CLASS zcl_mono_demo_fixed_discount DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_discount.
    METHODS constructor
      IMPORTING
        amount TYPE zif_mono_demo_discount=>ty_amount.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA amount TYPE zif_mono_demo_discount=>ty_amount.
ENDCLASS.

CLASS zcl_mono_demo_fixed_discount IMPLEMENTATION.
  METHOD constructor.
    me->amount = amount.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~apply.
    result = nmax( val1 = amount - me->amount val2 = 0 ).
  ENDMETHOD.

  METHOD zif_mono_demo_discount~description.
    result = |{ amount } off|.
  ENDMETHOD.
ENDCLASS.

