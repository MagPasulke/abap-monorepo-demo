CLASS zcl_mono_demo_multi_discount DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_discount.
    TYPES ty_discounts TYPE STANDARD TABLE OF REF TO zif_mono_demo_discount WITH EMPTY KEY.
    METHODS constructor
      IMPORTING
        discounts TYPE ty_discounts.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA discounts TYPE ty_discounts.
ENDCLASS.

CLASS zcl_mono_demo_multi_discount IMPLEMENTATION.
  METHOD constructor.
    me->discounts = discounts.
  ENDMETHOD.

  METHOD zif_mono_demo_discount~apply.
    result = REDUCE #( INIT current = amount
                       FOR discount IN discounts
                       NEXT current = discount->apply( current ) ).
  ENDMETHOD.

  METHOD zif_mono_demo_discount~description.
    result = concat_lines_of( table = VALUE string_table( FOR discount IN discounts ( discount->description( ) ) )
                              sep   = `, ` ).
  ENDMETHOD.
ENDCLASS.

