CLASS zcl_mono_demo_replenishment DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_proposal,
        product_id  TYPE zmono_demo_product_id,
        warehouse   TYPE zmono_demo_warehouse,
        available   TYPE i,
        demand      TYPE i,
        proposed    TYPE i,
        cost        TYPE zmono_demo_amount,
        priority    TYPE i,
        reason      TYPE string,
      END OF ty_proposal,
      ty_proposals TYPE STANDARD TABLE OF ty_proposal WITH DEFAULT KEY.

    METHODS constructor
      IMPORTING io_ledger TYPE REF TO zcl_mono_demo_stock_ledger OPTIONAL.
    METHODS propose
      IMPORTING iv_category         TYPE char10 OPTIONAL
                iv_horizon_days     TYPE i DEFAULT 30
      RETURNING VALUE(rt_proposals) TYPE ty_proposals.
    METHODS execute
      IMPORTING it_proposals TYPE ty_proposals.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA mo_ledger TYPE REF TO zcl_mono_demo_stock_ledger.
    DATA mo_pricing TYPE REF TO zcl_mono_demo_pricing_engine.

    METHODS open_demand
      IMPORTING iv_product_id    TYPE zmono_demo_product_id
      RETURNING VALUE(rv_demand) TYPE i.
    METHODS safety_stock
      IMPORTING is_product         TYPE zmono_demo_prod
      RETURNING VALUE(rv_quantity) TYPE i.
ENDCLASS.

CLASS zcl_mono_demo_replenishment IMPLEMENTATION.
  METHOD constructor.
    IF io_ledger IS BOUND.
      mo_ledger = io_ledger.
    ELSE.
      mo_ledger = zcl_mono_demo_stock_ledger=>get_instance( ).
    ENDIF.
    CREATE OBJECT mo_pricing.
  ENDMETHOD.

  METHOD propose.
    DATA lt_products TYPE STANDARD TABLE OF zmono_demo_prod.
    DATA ls_product TYPE zmono_demo_prod.
    DATA ls_proposal TYPE ty_proposal.
    DATA lv_safety TYPE i.
    DATA lv_daily TYPE p LENGTH 10 DECIMALS 2.

    IF iv_category IS INITIAL.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE active = abap_true.
    ELSE.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE active = abap_true AND category = iv_category.
    ENDIF.

    LOOP AT lt_products INTO ls_product.
      CLEAR ls_proposal.
      ls_proposal-product_id = ls_product-product_id.
      ls_proposal-warehouse = zcl_mono_demo_utils=>c_default_warehouse.
      ls_proposal-available = mo_ledger->available( ls_product-product_id ).
      ls_proposal-demand = open_demand( ls_product-product_id ).
      lv_safety = safety_stock( ls_product ).

      IF ls_proposal-available - ls_proposal-demand < lv_safety.
        ls_proposal-proposed = lv_safety + ls_proposal-demand - ls_proposal-available.
        IF iv_horizon_days > 30.
          lv_daily = ls_proposal-demand / 30.
          ls_proposal-proposed = ls_proposal-proposed + lv_daily * ( iv_horizon_days - 30 ).
        ENDIF.
        IF ls_proposal-available = 0.
          ls_proposal-priority = 1.
          ls_proposal-reason = 'Out of stock'.
        ELSEIF ls_proposal-available < ls_proposal-demand.
          ls_proposal-priority = 2.
          ls_proposal-reason = 'Demand exceeds stock'.
        ELSE.
          ls_proposal-priority = 3.
          ls_proposal-reason = 'Below safety stock'.
        ENDIF.
        CASE ls_product-category.
          WHEN 'GARDEN'.
            IF zcl_mono_demo_utils=>is_weekend( sy-datum ) = abap_true.
              ls_proposal-priority = ls_proposal-priority + 1.
            ENDIF.
          WHEN 'OFFICE'.
            IF ls_proposal-proposed < 10.
              ls_proposal-proposed = 10.
            ENDIF.
          WHEN OTHERS.
        ENDCASE.
        ls_proposal-cost = mo_pricing->calculate_price( iv_product_id  = ls_product-product_id
                                                        iv_customer_id = space
                                                        iv_quantity    = ls_proposal-proposed ) * ls_proposal-proposed * 60 / 100.
        APPEND ls_proposal TO rt_proposals.
      ENDIF.
    ENDLOOP.
    SORT rt_proposals BY priority product_id.
  ENDMETHOD.

  METHOD execute.
    DATA ls_proposal TYPE ty_proposal.

    LOOP AT it_proposals INTO ls_proposal WHERE proposed > 0.
      mo_ledger->receive( iv_product_id = ls_proposal-product_id
                          iv_warehouse  = ls_proposal-warehouse
                          iv_quantity   = ls_proposal-proposed ).
    ENDLOOP.
  ENDMETHOD.

  METHOD open_demand.
    DATA lo_invoice TYPE REF TO zcl_mono_demo_invoice.
    DATA ls_line TYPE zcl_mono_demo_invoice=>ty_line.
    DATA lv_open TYPE i.

    SELECT COUNT(*) FROM zmono_demo_invh INTO lv_open
      WHERE status = zcl_mono_demo_order_status=>status-new.
    rv_demand = lv_open.
    lo_invoice = mo_ledger->last_invoice( ).
    IF lo_invoice IS BOUND.
      LOOP AT lo_invoice->get_lines( ) INTO ls_line WHERE product_id = iv_product_id.
        rv_demand = rv_demand + ls_line-quantity.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD safety_stock.
    IF is_product-list_price > 500.
      rv_quantity = 2.
    ELSEIF is_product-list_price > 100.
      rv_quantity = 5.
    ELSE.
      rv_quantity = 20.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

