CLASS zcl_mono_demo_tiered_discount DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_discount.
    TYPES:
      BEGIN OF ty_tier,
        threshold TYPE zif_mono_demo_discount=>ty_amount,
        percent   TYPE zif_mono_demo_discount=>ty_amount,
      END OF ty_tier,
      ty_tiers TYPE STANDARD TABLE OF ty_tier WITH EMPTY KEY.
    METHODS constructor
      IMPORTING
        tiers TYPE ty_tiers.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA tiers TYPE ty_tiers.
    METHODS percent_for
      IMPORTING
        amount        TYPE zif_mono_demo_discount=>ty_amount
      RETURNING
        VALUE(result) TYPE zif_mono_demo_discount=>ty_amount.
ENDCLASS.

CLASS zcl_mono_demo_tiered_discount IMPLEMENTATION.
  METHOD constructor.
    me->tiers = tiers.
    SORT me->tiers BY threshold DESCENDING.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~apply.
    result = amount - amount * percent_for( amount ) / 100.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~description.
    result = |Tiered ({ lines( tiers ) } tiers)|.
  ENDMETHOD.

  METHOD percent_for.
    LOOP AT tiers INTO DATA(tier) WHERE threshold <= amount.
      result = tier-percent.
      RETURN.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

