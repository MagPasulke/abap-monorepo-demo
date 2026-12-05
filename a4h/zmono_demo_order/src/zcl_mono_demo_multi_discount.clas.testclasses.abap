CLASS ltcl_multi_discount DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS applies_in_sequence FOR TESTING.
    METHODS fixed_never_below_zero FOR TESTING.
    METHODS joins_descriptions FOR TESTING.
ENDCLASS.

CLASS ltcl_multi_discount IMPLEMENTATION.
  METHOD applies_in_sequence.
    DATA(cut) = NEW zcl_mono_demo_multi_discount( VALUE #( ( NEW zcl_mono_demo_percent_discount( percent = 10 ) )
                                                           ( NEW zcl_mono_demo_fixed_discount( 5 ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 85 act = CAST zif_mono_demo_discount( cut )->apply( 100 ) ).
  ENDMETHOD.

  METHOD fixed_never_below_zero.
    DATA(cut) = CAST zif_mono_demo_discount( NEW zcl_mono_demo_fixed_discount( 50 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = cut->apply( 20 ) ).
  ENDMETHOD.

  METHOD joins_descriptions.
    DATA(cut) = CAST zif_mono_demo_discount( NEW zcl_mono_demo_multi_discount(
      VALUE #( ( NEW zcl_mono_demo_no_discount( ) ) ( NEW zcl_mono_demo_fixed_discount( 5 ) ) ) ) ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*,*' act = cut->description( ) ).
  ENDMETHOD.
ENDCLASS.
