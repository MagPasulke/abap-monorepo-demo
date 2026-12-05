CLASS zcl_mono_demo_stock_ledger DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_movement,
        product_id TYPE zmono_demo_product_id,
        warehouse  TYPE zmono_demo_warehouse,
        quantity   TYPE i,
        reference  TYPE char10,
        posted_on  TYPE d,
      END OF ty_movement,
      ty_movements TYPE STANDARD TABLE OF ty_movement WITH DEFAULT KEY.

    CLASS-METHODS get_instance
      RETURNING VALUE(ro_instance) TYPE REF TO zcl_mono_demo_stock_ledger.
    METHODS available
      IMPORTING iv_product_id      TYPE zmono_demo_product_id
                iv_warehouse       TYPE zmono_demo_warehouse OPTIONAL
      RETURNING VALUE(rv_quantity) TYPE i.
    METHODS reserve
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_quantity   TYPE i
      RETURNING VALUE(rv_ok)  TYPE abap_bool.
    METHODS release
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_quantity   TYPE i.
    METHODS receive
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_warehouse  TYPE zmono_demo_warehouse
                iv_quantity   TYPE i.
    METHODS post_goods_issue
      IMPORTING io_invoice   TYPE REF TO zcl_mono_demo_invoice
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS reverse_goods_issue
      IMPORTING io_invoice TYPE REF TO zcl_mono_demo_invoice.
    METHODS movements
      RETURNING VALUE(rt_movements) TYPE ty_movements.
    METHODS last_invoice
      RETURNING VALUE(ro_invoice) TYPE REF TO zcl_mono_demo_invoice.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA go_instance TYPE REF TO zcl_mono_demo_stock_ledger.
    DATA mt_movements TYPE ty_movements.
    DATA mo_last_invoice TYPE REF TO zcl_mono_demo_invoice.
    DATA mv_simulation TYPE abap_bool.

    METHODS pick_warehouse
      IMPORTING iv_product_id       TYPE zmono_demo_product_id
                iv_quantity         TYPE i
      RETURNING VALUE(rv_warehouse) TYPE zmono_demo_warehouse.
    METHODS book
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_warehouse  TYPE zmono_demo_warehouse
                iv_quantity   TYPE i
                iv_reference  TYPE char10.
ENDCLASS.

CLASS zcl_mono_demo_stock_ledger IMPLEMENTATION.
  METHOD get_instance.
    IF go_instance IS NOT BOUND.
      CREATE OBJECT go_instance.
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.

  METHOD available.
    DATA lv_quantity TYPE i.
    DATA lv_reserved TYPE i.

    IF iv_warehouse IS INITIAL.
      SELECT SUM( quantity ) SUM( reserved ) FROM zmono_demo_stck
        INTO (lv_quantity, lv_reserved)
        WHERE product_id = iv_product_id.
    ELSE.
      SELECT SINGLE quantity reserved FROM zmono_demo_stck
        INTO (lv_quantity, lv_reserved)
        WHERE product_id = iv_product_id
          AND warehouse = iv_warehouse.
    ENDIF.
    rv_quantity = lv_quantity - lv_reserved.
    IF rv_quantity < 0.
      rv_quantity = 0.
    ENDIF.
  ENDMETHOD.

  METHOD reserve.
    DATA lv_warehouse TYPE zmono_demo_warehouse.

    IF available( iv_product_id ) < iv_quantity.
      zcl_mono_demo_utils=>log( |Reservation failed for { iv_product_id }| ).
      rv_ok = abap_false.
      RETURN.
    ENDIF.
    lv_warehouse = pick_warehouse( iv_product_id = iv_product_id iv_quantity = iv_quantity ).
    UPDATE zmono_demo_stck SET reserved = reserved + iv_quantity
      WHERE product_id = iv_product_id
        AND warehouse = lv_warehouse.
    rv_ok = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD release.
    UPDATE zmono_demo_stck SET reserved = reserved - iv_quantity
      WHERE product_id = iv_product_id
        AND reserved >= iv_quantity.
  ENDMETHOD.

  METHOD receive.
    DATA ls_stock TYPE zmono_demo_stck.

    SELECT SINGLE * FROM zmono_demo_stck INTO ls_stock
      WHERE product_id = iv_product_id
        AND warehouse = iv_warehouse.
    IF sy-subrc <> 0.
      ls_stock-product_id = iv_product_id.
      ls_stock-warehouse = iv_warehouse.
      ls_stock-quantity = iv_quantity.
      INSERT zmono_demo_stck FROM ls_stock.
    ELSE.
      ls_stock-quantity = ls_stock-quantity + iv_quantity.
      MODIFY zmono_demo_stck FROM ls_stock.
    ENDIF.
    book( iv_product_id = iv_product_id iv_warehouse = iv_warehouse iv_quantity = iv_quantity iv_reference = 'RECEIPT' ).
  ENDMETHOD.

  METHOD post_goods_issue.
    DATA lt_lines TYPE zcl_mono_demo_invoice=>ty_lines.
    DATA ls_line TYPE zcl_mono_demo_invoice=>ty_line.
    DATA lv_warehouse TYPE zmono_demo_warehouse.

    rv_ok = abap_true.
    lt_lines = io_invoice->get_lines( ).
    LOOP AT lt_lines INTO ls_line.
      IF available( ls_line-product_id ) < ls_line-quantity.
        rv_ok = abap_false.
        zcl_mono_demo_utils=>log( |Goods issue { io_invoice->invoice_id( ) }: { ls_line-product_id } short| ).
        RETURN.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_lines INTO ls_line.
      lv_warehouse = pick_warehouse( iv_product_id = ls_line-product_id iv_quantity = ls_line-quantity ).
      UPDATE zmono_demo_stck SET quantity = quantity - ls_line-quantity
        WHERE product_id = ls_line-product_id
          AND warehouse = lv_warehouse.
      book( iv_product_id = ls_line-product_id
            iv_warehouse  = lv_warehouse
            iv_quantity   = 0 - ls_line-quantity
            iv_reference  = io_invoice->invoice_id( ) ).
    ENDLOOP.
    mo_last_invoice = io_invoice.
  ENDMETHOD.

  METHOD reverse_goods_issue.
    DATA ls_movement TYPE ty_movement.

    LOOP AT mt_movements INTO ls_movement WHERE reference = io_invoice->invoice_id( ).
      UPDATE zmono_demo_stck SET quantity = quantity - ls_movement-quantity
        WHERE product_id = ls_movement-product_id
          AND warehouse = ls_movement-warehouse.
      book( iv_product_id = ls_movement-product_id
            iv_warehouse  = ls_movement-warehouse
            iv_quantity   = 0 - ls_movement-quantity
            iv_reference  = 'REVERSAL' ).
    ENDLOOP.
    IF mo_last_invoice = io_invoice.
      CLEAR mo_last_invoice.
    ENDIF.
  ENDMETHOD.

  METHOD movements.
    rt_movements = mt_movements.
  ENDMETHOD.

  METHOD last_invoice.
    ro_invoice = mo_last_invoice.
  ENDMETHOD.

  METHOD pick_warehouse.
    DATA lt_stock TYPE STANDARD TABLE OF zmono_demo_stck.
    DATA ls_stock TYPE zmono_demo_stck.

    SELECT * FROM zmono_demo_stck INTO TABLE lt_stock
      WHERE product_id = iv_product_id.
    SORT lt_stock BY quantity DESCENDING.
    LOOP AT lt_stock INTO ls_stock.
      IF ls_stock-quantity - ls_stock-reserved >= iv_quantity.
        rv_warehouse = ls_stock-warehouse.
        RETURN.
      ENDIF.
    ENDLOOP.
    rv_warehouse = zcl_mono_demo_utils=>c_default_warehouse.
  ENDMETHOD.

  METHOD book.
    DATA ls_movement TYPE ty_movement.

    ls_movement-product_id = iv_product_id.
    ls_movement-warehouse = iv_warehouse.
    ls_movement-quantity = iv_quantity.
    ls_movement-reference = iv_reference.
    ls_movement-posted_on = sy-datum.
    APPEND ls_movement TO mt_movements.
  ENDMETHOD.
ENDCLASS.

