CLASS zcl_mono_demo_order DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_item,
        product  TYPE string,
        quantity TYPE i,
        price    TYPE zif_mono_demo_discount=>ty_amount,
      END OF ty_item,
      ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    METHODS constructor
      IMPORTING
        discount TYPE REF TO zif_mono_demo_discount
        logger   TYPE REF TO zif_mono_demo_logger.
    METHODS add_item
      IMPORTING
        item TYPE ty_item.
    METHODS change_quantity
      IMPORTING
        product  TYPE string
        quantity TYPE i
      RAISING
        zcx_mono_demo_order_error.
    METHODS remove_item
      IMPORTING
        product TYPE string
      RAISING
        zcx_mono_demo_order_error.
    METHODS items
      RETURNING
        VALUE(result) TYPE ty_items.
    METHODS subtotal
      RETURNING
        VALUE(result) TYPE zif_mono_demo_discount=>ty_amount.
    METHODS total
      RETURNING
        VALUE(result) TYPE zif_mono_demo_discount=>ty_amount.
    METHODS status
      RETURNING
        VALUE(result) TYPE zmono_demo_status.
    METHODS confirm
      RAISING
        zcx_mono_demo_order_error.
    METHODS ship
      RAISING
        zcx_mono_demo_order_error.
    METHODS mark_invoiced
      RAISING
        zcx_mono_demo_order_error.
    METHODS cancel
      RAISING
        zcx_mono_demo_order_error.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA discount TYPE REF TO zif_mono_demo_discount.
    DATA logger TYPE REF TO zif_mono_demo_logger.
    DATA order_items TYPE ty_items.
    DATA order_status TYPE REF TO zcl_mono_demo_order_status.

    METHODS ensure_editable
      RAISING
        zcx_mono_demo_order_error.
    METHODS ensure_item_exists
      IMPORTING
        product TYPE string
      RAISING
        zcx_mono_demo_order_error.
    METHODS change_status
      IMPORTING
        target TYPE zmono_demo_status
      RAISING
        zcx_mono_demo_order_error.
ENDCLASS.

CLASS zcl_mono_demo_order IMPLEMENTATION.
  METHOD constructor.
    me->discount = discount.
    me->logger = logger.
    order_status = NEW #( ).
  ENDMETHOD.

  METHOD add_item.
    ASSIGN order_items[ product = item-product ] TO FIELD-SYMBOL(<existing>).
    IF sy-subrc = 0.
      <existing>-quantity = <existing>-quantity + item-quantity.
    ELSE.
      APPEND item TO order_items.
    ENDIF.
    logger->info( |Added { item-quantity } x { item-product }| ).
  ENDMETHOD.

  METHOD change_quantity.
    ensure_editable( ).
    ensure_item_exists( product ).
    IF quantity <= 0.
      RAISE EXCEPTION NEW zcx_mono_demo_order_error( text = |Quantity must be positive| ).
    ENDIF.
    order_items[ product = product ]-quantity = quantity.
    logger->info( |Changed { product } to { quantity }| ).
  ENDMETHOD.

  METHOD remove_item.
    ensure_editable( ).
    ensure_item_exists( product ).
    DELETE order_items WHERE product = product.
    logger->info( |Removed { product }| ).
  ENDMETHOD.

  METHOD items.
    result = order_items.
  ENDMETHOD.

  METHOD subtotal.
    result = REDUCE #( INIT sum = CONV zif_mono_demo_discount=>ty_amount( 0 )
                       FOR item IN order_items
                       NEXT sum = sum + item-quantity * item-price ).
  ENDMETHOD.

  METHOD total.
    result = discount->apply( subtotal( ) ).
    logger->info( |Total { result } ({ discount->description( ) })| ).
  ENDMETHOD.

  METHOD status.
    result = order_status->current( ).
  ENDMETHOD.

  METHOD confirm.
    IF order_items IS INITIAL.
      RAISE EXCEPTION NEW zcx_mono_demo_order_error( text = |Empty order cannot be confirmed| ).
    ENDIF.
    change_status( zcl_mono_demo_order_status=>status-confirmed ).
  ENDMETHOD.

  METHOD ship.
    change_status( zcl_mono_demo_order_status=>status-shipped ).
  ENDMETHOD.

  METHOD mark_invoiced.
    change_status( zcl_mono_demo_order_status=>status-invoiced ).
  ENDMETHOD.

  METHOD cancel.
    change_status( zcl_mono_demo_order_status=>status-cancelled ).
  ENDMETHOD.

  METHOD ensure_editable.
    IF order_status->is_editable( ) = abap_false.
      RAISE EXCEPTION NEW zcx_mono_demo_order_error( text = |Order in status { status( ) } is not editable| ).
    ENDIF.
  ENDMETHOD.

  METHOD ensure_item_exists.
    IF NOT line_exists( order_items[ product = product ] ).
      RAISE EXCEPTION NEW zcx_mono_demo_order_error( text = |Item { product } not found| ).
    ENDIF.
  ENDMETHOD.

  METHOD change_status.
    DATA(previous) = status( ).
    order_status->change_to( target ).
    logger->info( |Status { previous } -> { target }| ).
  ENDMETHOD.
ENDCLASS.

