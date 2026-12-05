CLASS ltcl_tiered_discount DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_mono_demo_discount.
    METHODS setup.
    METHODS keeps_amount_below_tiers FOR TESTING.
    METHODS applies_matching_tier FOR TESTING.
    METHODS applies_highest_tier FOR TESTING.
ENDCLASS.

CLASS ltcl_tiered_discount IMPLEMENTATION.
  METHOD setup.
    cut = NEW zcl_mono_demo_tiered_discount( VALUE #( ( threshold = 100 percent = 5 )
                                                      ( threshold = 500 percent = 10 ) ) ).
  ENDMETHOD.

  METHOD keeps_amount_below_tiers.
    cl_abap_unit_assert=>assert_equals( exp = 50 act = cut->apply( 50 ) ).
  ENDMETHOD.

  METHOD applies_matching_tier.
    cl_abap_unit_assert=>assert_equals( exp = 190 act = cut->apply( 200 ) ).
  ENDMETHOD.

  METHOD applies_highest_tier.
    cl_abap_unit_assert=>assert_equals( exp = 900 act = cut->apply( 1000 ) ).
  ENDMETHOD.
ENDCLASS.
