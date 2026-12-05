CLASS zcl_mono_demo_credit_note DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING io_invoice TYPE REF TO zcl_mono_demo_invoice.
    METHODS add_return
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_quantity   TYPE i
                iv_damaged    TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_ok)  TYPE abap_bool.
    METHODS amount
      RETURNING VALUE(rv_amount) TYPE zmono_demo_amount.
    METHODS post
      RETURNING VALUE(rv_ok) TYPE abap_bool.
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_return,
        product_id TYPE zmono_demo_product_id,
        quantity   TYPE i,
        damaged    TYPE abap_bool,
        amount     TYPE zmono_demo_amount,
      END OF ty_return,
      ty_returns TYPE STANDARD TABLE OF ty_return WITH DEFAULT KEY.
    DATA mo_invoice TYPE REF TO zcl_mono_demo_invoice.
    DATA mt_returns TYPE ty_returns.
    DATA mv_posted TYPE abap_bool.
ENDCLASS.

CLASS zcl_mono_demo_credit_note IMPLEMENTATION.
  METHOD constructor.
    mo_invoice = io_invoice.
  ENDMETHOD.

  METHOD add_return.
    DATA ls_line TYPE zcl_mono_demo_invoice=>ty_line.
    DATA ls_return TYPE ty_return.
    DATA lv_returned TYPE i.

    IF mv_posted = abap_true.
      RETURN.
    ENDIF.
    READ TABLE mo_invoice->get_lines( ) INTO ls_line WITH KEY product_id = iv_product_id.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    LOOP AT mt_returns INTO ls_return WHERE product_id = iv_product_id.
      lv_returned = lv_returned + ls_return-quantity.
    ENDLOOP.
    IF lv_returned + iv_quantity > ls_line-quantity.
      RETURN.
    ENDIF.
    CLEAR ls_return.
    ls_return-product_id = iv_product_id.
    ls_return-quantity = iv_quantity.
    ls_return-damaged = iv_damaged.
    ls_return-amount = ls_line-unit_price * iv_quantity.
    IF iv_damaged = abap_true.
      ls_return-amount = ls_return-amount * 50 / 100.
    ENDIF.
    APPEND ls_return TO mt_returns.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD amount.
    DATA ls_return TYPE ty_return.

    LOOP AT mt_returns INTO ls_return.
      rv_amount = rv_amount + ls_return-amount.
    ENDLOOP.
    rv_amount = zcl_mono_demo_utils=>gross_amount( rv_amount ).
  ENDMETHOD.

  METHOD post.
    DATA ls_return TYPE ty_return.
    DATA lo_ledger TYPE REF TO zcl_mono_demo_stock_ledger.

    IF mv_posted = abap_true OR mt_returns IS INITIAL.
      RETURN.
    ENDIF.
    lo_ledger = zcl_mono_demo_stock_ledger=>get_instance( ).
    LOOP AT mt_returns INTO ls_return WHERE damaged = abap_false.
      lo_ledger->receive( iv_product_id = ls_return-product_id
                          iv_warehouse  = zcl_mono_demo_utils=>c_default_warehouse
                          iv_quantity   = ls_return-quantity ).
    ENDLOOP.
    mv_posted = abap_true.
    zcl_mono_demo_utils=>log( |Credit note for { mo_invoice->invoice_id( ) }: { zcl_mono_demo_utils=>format_amount( amount( ) ) }| ).
    rv_ok = abap_true.
  ENDMETHOD.
ENDCLASS.

