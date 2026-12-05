CLASS zcl_mono_demo_inventory_count DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_count,
        product_id TYPE zmono_demo_product_id,
        warehouse  TYPE zmono_demo_warehouse,
        book_qty   TYPE i,
        counted    TYPE i,
        difference TYPE i,
        value      TYPE zmono_demo_amount,
        status     TYPE char1,
      END OF ty_count,
      ty_counts TYPE STANDARD TABLE OF ty_count WITH DEFAULT KEY.

    METHODS start
      IMPORTING iv_warehouse     TYPE zmono_demo_warehouse
      RETURNING VALUE(rt_counts) TYPE ty_counts.
    METHODS enter_count
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_counted    TYPE i
      CHANGING  ct_counts     TYPE ty_counts.
    METHODS post_differences
      IMPORTING it_counts       TYPE ty_counts
                iv_tolerance    TYPE zmono_demo_amount DEFAULT 50
      RETURNING VALUE(rt_log)   TYPE string_table.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA mv_warehouse TYPE zmono_demo_warehouse.
ENDCLASS.

CLASS zcl_mono_demo_inventory_count IMPLEMENTATION.
  METHOD start.
    DATA lt_stock TYPE STANDARD TABLE OF zmono_demo_stck.
    DATA ls_stock TYPE zmono_demo_stck.
    DATA ls_count TYPE ty_count.

    mv_warehouse = iv_warehouse.
    SELECT * FROM zmono_demo_stck INTO TABLE lt_stock WHERE warehouse = iv_warehouse.
    LOOP AT lt_stock INTO ls_stock.
      CLEAR ls_count.
      ls_count-product_id = ls_stock-product_id.
      ls_count-warehouse = ls_stock-warehouse.
      ls_count-book_qty = ls_stock-quantity.
      ls_count-status = 'O'.
      APPEND ls_count TO rt_counts.
    ENDLOOP.
  ENDMETHOD.

  METHOD enter_count.
    FIELD-SYMBOLS <ls_count> TYPE ty_count.

    READ TABLE ct_counts ASSIGNING <ls_count> WITH KEY product_id = iv_product_id.
    IF sy-subrc <> 0.
      APPEND INITIAL LINE TO ct_counts ASSIGNING <ls_count>.
      <ls_count>-product_id = iv_product_id.
      <ls_count>-warehouse = mv_warehouse.
    ENDIF.
    <ls_count>-counted = iv_counted.
    <ls_count>-difference = iv_counted - <ls_count>-book_qty.
    <ls_count>-value = <ls_count>-difference * zcl_mono_demo_utils=>get_list_price( iv_product_id ).
    <ls_count>-status = 'C'.
  ENDMETHOD.

  METHOD post_differences.
    DATA ls_count TYPE ty_count.
    DATA lv_abs TYPE zmono_demo_amount.
    DATA lo_ledger TYPE REF TO zcl_mono_demo_stock_ledger.

    lo_ledger = zcl_mono_demo_stock_ledger=>get_instance( ).
    LOOP AT it_counts INTO ls_count.
      IF ls_count-status <> 'C'.
        APPEND |{ ls_count-product_id }: not counted| TO rt_log.
        CONTINUE.
      ENDIF.
      IF ls_count-difference = 0.
        CONTINUE.
      ENDIF.
      lv_abs = abs( ls_count-value ).
      IF lv_abs > iv_tolerance.
        IF zcl_mono_demo_utils=>is_user_locked( ) = abap_true.
          APPEND |{ ls_count-product_id }: user locked| TO rt_log.
          CONTINUE.
        ENDIF.
        APPEND |{ ls_count-product_id }: difference { ls_count-difference } ({ zcl_mono_demo_utils=>format_amount( ls_count-value ) }) needs approval| TO rt_log.
        CONTINUE.
      ENDIF.
      IF ls_count-difference > 0.
        lo_ledger->receive( iv_product_id = ls_count-product_id
                            iv_warehouse  = ls_count-warehouse
                            iv_quantity   = ls_count-difference ).
      ELSE.
        UPDATE zmono_demo_stck SET quantity = ls_count-counted
          WHERE product_id = ls_count-product_id
            AND warehouse = ls_count-warehouse.
      ENDIF.
      APPEND |{ ls_count-product_id }: { ls_count-difference } posted| TO rt_log.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

