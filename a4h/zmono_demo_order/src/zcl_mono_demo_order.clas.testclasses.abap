CLASS ltcl_logger_double DEFINITION FINAL FOR TESTING.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_logger PARTIALLY IMPLEMENTED.
ENDCLASS.

CLASS ltcl_logger_double IMPLEMENTATION.
  METHOD zif_mono_demo_logger~info.
    RETURN.
  ENDMETHOD.
ENDCLASS.

CLASS ltcl_order DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS sums_items_without_discount FOR TESTING.
    METHODS applies_percent_discount FOR TESTING.
    METHODS merges_same_product FOR TESTING.
    METHODS changes_quantity FOR TESTING RAISING cx_static_check.
    METHODS rejects_zero_quantity FOR TESTING.
    METHODS removes_item FOR TESTING RAISING cx_static_check.
    METHODS rejects_unknown_item FOR TESTING.
    METHODS runs_through_lifecycle FOR TESTING RAISING cx_static_check.
    METHODS blocks_edit_after_confirm FOR TESTING RAISING cx_static_check.
    METHODS rejects_empty_confirm FOR TESTING.
    METHODS create_order
      IMPORTING
        discount      TYPE REF TO zif_mono_demo_discount
      RETURNING
        VALUE(result) TYPE REF TO zcl_mono_demo_order.
ENDCLASS.

CLASS ltcl_order IMPLEMENTATION.
  METHOD sums_items_without_discount.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 40 act = order->total( ) ).
  ENDMETHOD.

  METHOD applies_percent_discount.
    DATA(order) = create_order( NEW zcl_mono_demo_percent_discount( percent = 25 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 30 act = order->total( ) ).
  ENDMETHOD.

  METHOD merges_same_product.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    order->add_item( VALUE #( product = `Pen` quantity = 3 price = 5 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( order->items( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 55 act = order->subtotal( ) ).
  ENDMETHOD.

  METHOD changes_quantity.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    order->change_quantity( product = `Book` quantity = 2 ).
    cl_abap_unit_assert=>assert_equals( exp = 70 act = order->subtotal( ) ).
  ENDMETHOD.

  METHOD rejects_zero_quantity.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    TRY.
        order->change_quantity( product = `Book` quantity = 0 ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_order_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD removes_item.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    order->remove_item( `Pen` ).
    cl_abap_unit_assert=>assert_equals( exp = 30 act = order->subtotal( ) ).
  ENDMETHOD.

  METHOD rejects_unknown_item.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    TRY.
        order->remove_item( `Lamp` ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_order_error INTO DATA(error).
        cl_abap_unit_assert=>assert_char_cp( exp = '*Lamp*' act = error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD runs_through_lifecycle.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    order->confirm( ).
    order->ship( ).
    order->mark_invoiced( ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_mono_demo_order_status=>status-invoiced act = order->status( ) ).
  ENDMETHOD.

  METHOD blocks_edit_after_confirm.
    DATA(order) = create_order( NEW zcl_mono_demo_no_discount( ) ).
    order->confirm( ).
    TRY.
        order->remove_item( `Pen` ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_order_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD rejects_empty_confirm.
    DATA(order) = NEW zcl_mono_demo_order( discount = NEW zcl_mono_demo_no_discount( ) logger = NEW ltcl_logger_double( ) ).
    TRY.
        order->confirm( ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_order_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD create_order.
    result = NEW zcl_mono_demo_order( discount = discount logger = NEW ltcl_logger_double( ) ).
    result->add_item( VALUE #( product = `Pen` quantity = 2 price = 5 ) ).
    result->add_item( VALUE #( product = `Book` quantity = 1 price = 30 ) ).
  ENDMETHOD.
ENDCLASS.
