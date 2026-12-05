CLASS zcl_mono_demo_price_list DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_entry,
        product_id  TYPE zmono_demo_product_id,
        description TYPE char40,
        category    TYPE char10,
        list_price  TYPE zmono_demo_amount,
        net_price   TYPE zmono_demo_amount,
        discount    TYPE p LENGTH 5 DECIMALS 2,
        stock       TYPE i,
        blocked     TYPE abap_bool,
      END OF ty_entry,
      ty_entries TYPE STANDARD TABLE OF ty_entry WITH DEFAULT KEY.

    CLASS-METHODS build
      IMPORTING iv_customer_id    TYPE zmono_demo_customer_id
                iv_category       TYPE char10 OPTIONAL
                iv_quantity       TYPE i DEFAULT 1
      RETURNING VALUE(rt_entries) TYPE ty_entries.
    CLASS-METHODS compare
      IMPORTING iv_customer_a    TYPE zmono_demo_customer_id
                iv_customer_b    TYPE zmono_demo_customer_id
      RETURNING VALUE(rt_result) TYPE string_table.
    CLASS-METHODS to_text
      IMPORTING it_entries     TYPE ty_entries
      RETURNING VALUE(rt_text) TYPE string_table.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS customer_rate
      IMPORTING iv_customer_id TYPE zmono_demo_customer_id
                iv_category    TYPE char10
                iv_quantity    TYPE i
      RETURNING VALUE(rv_rate) TYPE zcl_mono_demo_pricing_engine=>ty_rate.
ENDCLASS.

CLASS zcl_mono_demo_price_list IMPLEMENTATION.
  METHOD build.
    DATA lt_products TYPE STANDARD TABLE OF zmono_demo_prod.
    DATA ls_product TYPE zmono_demo_prod.
    DATA ls_entry TYPE ty_entry.
    DATA lv_rate TYPE zcl_mono_demo_pricing_engine=>ty_rate.

    IF iv_category IS INITIAL.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE active = 'X'.
    ELSE.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE active = 'X' AND category = iv_category.
    ENDIF.

    LOOP AT lt_products INTO ls_product.
      CLEAR ls_entry.
      MOVE-CORRESPONDING ls_product TO ls_entry.
      lv_rate = customer_rate( iv_customer_id = iv_customer_id
                               iv_category    = ls_product-category
                               iv_quantity    = iv_quantity ).
      IF iv_quantity >= 100.
        ls_entry-net_price = ls_product-list_price * 90 / 100.
      ELSEIF iv_quantity >= 50.
        ls_entry-net_price = ls_product-list_price * 95 / 100.
      ELSEIF iv_quantity >= 10.
        ls_entry-net_price = ls_product-list_price * 98 / 100.
      ELSE.
        ls_entry-net_price = ls_product-list_price.
      ENDIF.
      ls_entry-net_price = ls_entry-net_price - ls_entry-net_price * lv_rate / 100.
      IF ls_entry-net_price < ls_product-list_price * 50 / 100.
        ls_entry-net_price = ls_product-list_price * 50 / 100.
      ENDIF.
      ls_entry-net_price = zcl_mono_demo_utils=>round_amount( iv_amount = ls_entry-net_price iv_step = '0.01' ).
      IF ls_product-list_price > 0.
        ls_entry-discount = ( ls_product-list_price - ls_entry-net_price ) * 100 / ls_product-list_price.
      ENDIF.
      ls_entry-stock = zcl_mono_demo_utils=>get_available_stock( ls_product-product_id ).
      IF ls_entry-stock < iv_quantity.
        ls_entry-blocked = abap_true.
      ENDIF.
      APPEND ls_entry TO rt_entries.
    ENDLOOP.
    SORT rt_entries BY category product_id.
  ENDMETHOD.

  METHOD compare.
    DATA lt_a TYPE ty_entries.
    DATA lt_b TYPE ty_entries.
    DATA ls_a TYPE ty_entry.
    DATA ls_b TYPE ty_entry.
    DATA lv_diff TYPE zmono_demo_amount.

    lt_a = build( iv_customer_a ).
    lt_b = build( iv_customer_b ).
    LOOP AT lt_a INTO ls_a.
      READ TABLE lt_b INTO ls_b WITH KEY product_id = ls_a-product_id.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      lv_diff = ls_a-net_price - ls_b-net_price.
      IF lv_diff <> 0.
        APPEND |{ ls_a-product_id }: { zcl_mono_demo_utils=>format_amount( ls_a-net_price ) } vs { zcl_mono_demo_utils=>format_amount( ls_b-net_price ) }| TO rt_result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD to_text.
    DATA ls_entry TYPE ty_entry.
    DATA lv_line TYPE string.

    LOOP AT it_entries INTO ls_entry.
      lv_line = |{ ls_entry-product_id } { ls_entry-description WIDTH = 40 } { zcl_mono_demo_utils=>format_amount( ls_entry-net_price ) WIDTH = 15 ALIGN = RIGHT }|.
      IF ls_entry-discount > 0.
        lv_line = |{ lv_line } (-{ ls_entry-discount }%)|.
      ENDIF.
      IF ls_entry-blocked = abap_true.
        lv_line = |{ lv_line } *|.
      ENDIF.
      APPEND lv_line TO rt_text.
    ENDLOOP.
  ENDMETHOD.

  METHOD customer_rate.
    DATA ls_customer TYPE scustom.

    ls_customer = zcl_mono_demo_utils=>get_customer( iv_customer_id ).
    IF ls_customer IS INITIAL.
      rv_rate = 0.
      RETURN.
    ENDIF.
    IF ls_customer-custtype = 'B'.
      IF ls_customer-discount >= 20.
        CASE iv_category.
          WHEN 'HOME' OR 'OFFICE'.
            IF iv_quantity >= 100.
              rv_rate = 20.
            ELSE.
              rv_rate = 10.
            ENDIF.
          WHEN 'GARDEN'.
            rv_rate = 12.
          WHEN OTHERS.
            rv_rate = 7.
        ENDCASE.
      ELSEIF ls_customer-discount >= 10.
        IF iv_quantity >= 20.
          rv_rate = 8.
        ELSE.
          rv_rate = 3.
        ENDIF.
      ELSE.
        IF iv_quantity >= 50.
          rv_rate = 6.
        ENDIF.
      ENDIF.
    ELSE.
      IF ls_customer-discount >= 15.
        CASE iv_category.
          WHEN 'HOME'.
            rv_rate = 8.
          WHEN 'OFFICE'.
            rv_rate = 9.
          WHEN 'GARDEN'.
            rv_rate = 6.
          WHEN OTHERS.
            rv_rate = 5.
        ENDCASE.
      ENDIF.
    ENDIF.
    rv_rate = rv_rate + ls_customer-discount / 4.
  ENDMETHOD.
ENDCLASS.

