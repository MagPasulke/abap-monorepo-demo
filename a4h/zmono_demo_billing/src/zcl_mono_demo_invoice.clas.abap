CLASS zcl_mono_demo_invoice DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_amount TYPE zmono_demo_amount.
    TYPES:
      BEGIN OF ty_line,
        product_id TYPE zmono_demo_product_id,
        quantity   TYPE i,
        unit_price TYPE ty_amount,
        net        TYPE ty_amount,
      END OF ty_line,
      ty_lines TYPE STANDARD TABLE OF ty_line WITH DEFAULT KEY.

    CLASS-METHODS create_from_order
      IMPORTING io_order          TYPE REF TO zcl_mono_demo_order
                iv_customer_id    TYPE zmono_demo_customer_id
      RETURNING VALUE(ro_invoice) TYPE REF TO zcl_mono_demo_invoice.
    CLASS-METHODS create_from_pricing
      IMPORTING is_result         TYPE zcl_mono_demo_pricing_engine=>ty_result
                iv_customer_id    TYPE zmono_demo_customer_id
      RETURNING VALUE(ro_invoice) TYPE REF TO zcl_mono_demo_invoice.
    METHODS constructor
      IMPORTING iv_customer_id TYPE zmono_demo_customer_id
                io_ledger      TYPE REF TO zcl_mono_demo_stock_ledger OPTIONAL.
    METHODS add_line
      IMPORTING is_line TYPE ty_line.
    METHODS get_lines
      RETURNING VALUE(rt_lines) TYPE ty_lines.
    METHODS invoice_id
      RETURNING VALUE(rv_id) TYPE char10.
    METHODS customer_id
      RETURNING VALUE(rv_id) TYPE zmono_demo_customer_id.
    METHODS status
      RETURNING VALUE(rv_status) TYPE zmono_demo_status.
    METHODS net_total
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS tax_total
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS gross_total
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS post
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS cancel.
    METHODS save.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA gv_next_number TYPE i.
    DATA mv_invoice_id TYPE char10.
    DATA mv_customer_id TYPE zmono_demo_customer_id.
    DATA mv_status TYPE zmono_demo_status.
    DATA mt_lines TYPE ty_lines.
    DATA mo_ledger TYPE REF TO zcl_mono_demo_stock_ledger.
    DATA mv_created_on TYPE d.
ENDCLASS.

CLASS zcl_mono_demo_invoice IMPLEMENTATION.
  METHOD create_from_order.
    DATA ls_item TYPE zcl_mono_demo_order=>ty_item.
    DATA ls_line TYPE ty_line.

    CREATE OBJECT ro_invoice EXPORTING iv_customer_id = iv_customer_id.
    LOOP AT io_order->items( ) INTO ls_item.
      CLEAR ls_line.
      ls_line-product_id = to_upper( ls_item-product ).
      ls_line-quantity = ls_item-quantity.
      ls_line-unit_price = ls_item-price.
      ro_invoice->add_line( ls_line ).
    ENDLOOP.
    TRY.
        io_order->mark_invoiced( ).
      CATCH zcx_mono_demo_order_error.
    ENDTRY.
  ENDMETHOD.

  METHOD create_from_pricing.
    DATA ls_price TYPE zcl_mono_demo_pricing_engine=>ty_line.
    DATA ls_line TYPE ty_line.

    CREATE OBJECT ro_invoice EXPORTING iv_customer_id = iv_customer_id.
    LOOP AT is_result-lines INTO ls_price WHERE status = zcl_mono_demo_order_status=>status-new.
      CLEAR ls_line.
      ls_line-product_id = ls_price-product_id.
      ls_line-quantity = ls_price-quantity.
      IF ls_price-quantity > 0.
        ls_line-unit_price = ls_price-net_price / ls_price-quantity.
      ENDIF.
      ro_invoice->add_line( ls_line ).
    ENDLOOP.
  ENDMETHOD.

  METHOD constructor.
    gv_next_number = gv_next_number + 1.
    mv_invoice_id = |INV{ gv_next_number WIDTH = 7 ALIGN = RIGHT PAD = '0' }|.
    mv_customer_id = iv_customer_id.
    mv_status = zcl_mono_demo_order_status=>status-new.
    mv_created_on = sy-datum.
    IF io_ledger IS BOUND.
      mo_ledger = io_ledger.
    ELSE.
      mo_ledger = zcl_mono_demo_stock_ledger=>get_instance( ).
    ENDIF.
  ENDMETHOD.

  METHOD add_line.
    DATA ls_line TYPE ty_line.

    ls_line = is_line.
    ls_line-net = ls_line-unit_price * ls_line-quantity.
    APPEND ls_line TO mt_lines.
  ENDMETHOD.

  METHOD get_lines.
    rt_lines = mt_lines.
  ENDMETHOD.

  METHOD invoice_id.
    rv_id = mv_invoice_id.
  ENDMETHOD.

  METHOD customer_id.
    rv_id = mv_customer_id.
  ENDMETHOD.

  METHOD status.
    rv_status = mv_status.
  ENDMETHOD.

  METHOD net_total.
    DATA ls_line TYPE ty_line.

    LOOP AT mt_lines INTO ls_line.
      rv_amount = rv_amount + ls_line-net.
    ENDLOOP.
  ENDMETHOD.

  METHOD tax_total.
    rv_amount = zcl_mono_demo_utils=>calc_tax( net_total( ) ).
  ENDMETHOD.

  METHOD gross_total.
    rv_amount = net_total( ) + tax_total( ).
  ENDMETHOD.

  METHOD post.
    IF mv_status <> zcl_mono_demo_order_status=>status-new.
      rv_ok = abap_false.
      RETURN.
    ENDIF.
    IF mt_lines IS INITIAL.
      rv_ok = abap_false.
      RETURN.
    ENDIF.
    rv_ok = mo_ledger->post_goods_issue( me ).
    IF rv_ok = abap_true.
      mv_status = zcl_mono_demo_order_status=>status-invoiced.
      save( ).
      zcl_mono_demo_utils=>log( |Invoice { mv_invoice_id } posted: { zcl_mono_demo_utils=>format_amount( gross_total( ) ) }| ).
    ENDIF.
  ENDMETHOD.

  METHOD cancel.
    IF mv_status = zcl_mono_demo_order_status=>status-invoiced.
      mo_ledger->reverse_goods_issue( me ).
    ENDIF.
    mv_status = zcl_mono_demo_order_status=>status-cancelled.
    save( ).
  ENDMETHOD.

  METHOD save.
    DATA ls_header TYPE zmono_demo_invh.

    ls_header-invoice_id = mv_invoice_id.
    ls_header-customer_id = mv_customer_id.
    ls_header-status = mv_status.
    ls_header-net_amount = net_total( ).
    ls_header-tax_amount = tax_total( ).
    ls_header-gross_amount = gross_total( ).
    ls_header-created_on = mv_created_on.
    ls_header-created_by = sy-uname.
    MODIFY zmono_demo_invh FROM ls_header.
  ENDMETHOD.
ENDCLASS.

