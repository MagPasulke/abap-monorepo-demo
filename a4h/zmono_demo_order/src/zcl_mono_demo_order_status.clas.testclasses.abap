CLASS ltcl_order_status DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CONSTANTS status LIKE zcl_mono_demo_order_status=>status VALUE zcl_mono_demo_order_status=>status.
    DATA cut TYPE REF TO zcl_mono_demo_order_status.
    METHODS setup.
    METHODS starts_as_new FOR TESTING.
    METHODS allows_confirm_from_new FOR TESTING RAISING cx_static_check.
    METHODS rejects_ship_from_new FOR TESTING.
    METHODS cancelled_is_final FOR TESTING RAISING cx_static_check.
    METHODS only_new_is_editable FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_order_status IMPLEMENTATION.
  METHOD setup.
    cut = NEW #( ).
  ENDMETHOD.

  METHOD starts_as_new.
    cl_abap_unit_assert=>assert_equals( exp = status-new act = cut->current( ) ).
  ENDMETHOD.

  METHOD allows_confirm_from_new.
    cut->change_to( status-confirmed ).
    cl_abap_unit_assert=>assert_equals( exp = status-confirmed act = cut->current( ) ).
  ENDMETHOD.

  METHOD rejects_ship_from_new.
    TRY.
        cut->change_to( status-shipped ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_order_error ##NO_HANDLER.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = status-new act = cut->current( ) ).
  ENDMETHOD.

  METHOD cancelled_is_final.
    cut->change_to( status-cancelled ).
    cl_abap_unit_assert=>assert_true( cut->is_final( ) ).
    cl_abap_unit_assert=>assert_false( cut->can_change_to( status-confirmed ) ).
  ENDMETHOD.

  METHOD only_new_is_editable.
    cl_abap_unit_assert=>assert_true( cut->is_editable( ) ).
    cut->change_to( status-confirmed ).
    cl_abap_unit_assert=>assert_false( cut->is_editable( ) ).
  ENDMETHOD.
ENDCLASS.
