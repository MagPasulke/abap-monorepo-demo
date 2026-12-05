REPORT zmono_demo_order_run.

PARAMETERS p_pct TYPE i DEFAULT 10.

START-OF-SELECTION.
  DATA discount TYPE REF TO zif_mono_demo_discount.
  IF p_pct > 0.
    discount = NEW zcl_mono_demo_percent_discount( percent = CONV #( p_pct ) ).
  ELSE.
    discount = NEW zcl_mono_demo_no_discount( ).
  ENDIF.

  DATA(logger) = NEW zcl_mono_demo_logger( ).
  DATA(order) = NEW zcl_mono_demo_order( discount = discount logger = logger ).
  order->add_item( VALUE #( product = `Keyboard` quantity = 1 price = '49.90' ) ).
  order->add_item( VALUE #( product = `Mouse` quantity = 2 price = '19.95' ) ).

  LOOP AT order->items( ) INTO DATA(item).
    WRITE / |{ item-quantity } x { item-product } à { zcl_mono_demo_utils=>format_amount( CONV #( item-price ) ) }|.
  ENDLOOP.
  ULINE.
  WRITE / |Subtotal: { zcl_mono_demo_utils=>format_amount( CONV #( order->subtotal( ) ) ) }|.
  WRITE / |Total:    { zcl_mono_demo_utils=>format_amount( CONV #( order->total( ) ) ) }|.
  WRITE / |Status:   { zcl_mono_demo_utils=>status_text( order->status( ) ) }|.
  ULINE.
  LOOP AT CAST zif_mono_demo_logger( logger )->messages( ) INTO DATA(message).
    WRITE / message.
  ENDLOOP.
