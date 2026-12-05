CLASS zcl_mono_demo_pricing_engine DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_amount TYPE zmono_demo_amount.
    TYPES ty_rate TYPE p LENGTH 6 DECIMALS 3.
    TYPES ty_line TYPE zmono_demo_s_price_line.
    TYPES ty_lines TYPE STANDARD TABLE OF ty_line WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_condition,
        cond_type      TYPE char4,
        category       TYPE char10,
        customer_group TYPE char2,
        min_quantity   TYPE i,
        value          TYPE ty_rate,
        is_percent     TYPE abap_bool,
        valid_from     TYPE d,
        valid_to       TYPE d,
      END OF ty_condition,
      ty_conditions TYPE STANDARD TABLE OF ty_condition WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_result,
        lines          TYPE ty_lines,
        net_total      TYPE ty_amount,
        discount_total TYPE ty_amount,
        freight        TYPE ty_amount,
        surcharge      TYPE ty_amount,
        tax            TYPE ty_amount,
        gross_total    TYPE ty_amount,
        messages       TYPE string_table,
        blocked        TYPE abap_bool,
      END OF ty_result.

    CONSTANTS:
      BEGIN OF c_cond,
        volume    TYPE char4 VALUE 'VOL',
        customer  TYPE char4 VALUE 'CUST',
        category  TYPE char4 VALUE 'CAT',
        promotion TYPE char4 VALUE 'PROM',
        season    TYPE char4 VALUE 'SEAS',
        freight   TYPE char4 VALUE 'FRT',
      END OF c_cond.

    METHODS constructor
      IMPORTING iv_pricing_date TYPE d DEFAULT sy-datum
                iv_country      TYPE char3 DEFAULT 'DE'.
    METHODS set_conditions
      IMPORTING it_conditions TYPE ty_conditions.
    METHODS set_debug
      IMPORTING iv_debug TYPE abap_bool.
    METHODS calculate_price
      IMPORTING iv_product_id   TYPE zmono_demo_product_id
                iv_customer_id  TYPE zmono_demo_customer_id
                iv_quantity     TYPE i
      RETURNING VALUE(rv_price) TYPE ty_amount.
    METHODS calculate_order
      IMPORTING it_lines         TYPE ty_lines
                iv_customer_id   TYPE zmono_demo_customer_id
                iv_promo_code    TYPE string OPTIONAL
                iv_express       TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rs_result) TYPE ty_result.
    METHODS simulate
      IMPORTING it_lines        TYPE ty_lines
                iv_customer_id  TYPE zmono_demo_customer_id
      RETURNING VALUE(rv_total) TYPE ty_amount.
    METHODS get_messages
      RETURNING VALUE(rt_messages) TYPE string_table.
METHODS export_price_list
      IMPORTING iv_category   TYPE char10 OPTIONAL
                iv_customer_id TYPE zmono_demo_customer_id OPTIONAL
                iv_separator  TYPE c DEFAULT ';'
      RETURNING VALUE(rt_csv) TYPE string_table.
METHODS check_consistency
      RETURNING VALUE(rt_issues) TYPE string_table.
METHODS recalculate_line
      IMPORTING iv_product_id   TYPE zmono_demo_product_id
                iv_new_quantity TYPE i
      CHANGING  cs_result       TYPE ty_result.
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_cache,
        product_id TYPE zmono_demo_product_id,
        price      TYPE ty_amount,
        category   TYPE char10,
      END OF ty_cache,
      ty_cache_tab TYPE HASHED TABLE OF ty_cache WITH UNIQUE KEY product_id.

    DATA mv_pricing_date TYPE d.
    DATA mv_country TYPE char3.
    DATA mt_conditions TYPE ty_conditions.
    DATA mt_messages TYPE string_table.
    DATA mt_cache TYPE ty_cache_tab.
    DATA mv_customer_group TYPE char2.
    DATA mv_customer_discount TYPE ty_rate.
    DATA mv_promo_code TYPE string.
    DATA mv_line_counter TYPE i.
    DATA mv_debug TYPE abap_bool.

    METHODS load_default_conditions.
    METHODS determine_customer_group
      IMPORTING iv_customer_id  TYPE zmono_demo_customer_id
      RETURNING VALUE(rv_group) TYPE char2.
    METHODS get_base_price
      IMPORTING iv_product_id   TYPE zmono_demo_product_id
      RETURNING VALUE(rv_price) TYPE ty_amount.
    METHODS get_category
      IMPORTING iv_product_id      TYPE zmono_demo_product_id
      RETURNING VALUE(rv_category) TYPE char10.
    METHODS determine_discount_rate
      IMPORTING is_line        TYPE ty_line
                iv_category    TYPE char10
                iv_group       TYPE char2
      RETURNING VALUE(rv_rate) TYPE ty_rate.
    METHODS apply_volume_scale
      IMPORTING iv_quantity     TYPE i
                iv_price        TYPE ty_amount
                iv_category     TYPE char10
      RETURNING VALUE(rv_price) TYPE ty_amount.
    METHODS apply_customer_discount
      IMPORTING iv_amount        TYPE ty_amount
                iv_group         TYPE char2
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS apply_seasonal_discount
      IMPORTING iv_amount        TYPE ty_amount
                iv_category      TYPE char10
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS apply_promotion
      IMPORTING iv_amount        TYPE ty_amount
                iv_category      TYPE char10
                iv_quantity      TYPE i
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS apply_bundle_discount
      CHANGING ct_lines TYPE ty_lines.
    METHODS apply_special_rules
      CHANGING cs_result TYPE ty_result.
    METHODS check_minimum_margin
      IMPORTING is_line      TYPE ty_line
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS cap_discount
      IMPORTING iv_list       TYPE ty_amount
                iv_net        TYPE ty_amount
      RETURNING VALUE(rv_net) TYPE ty_amount.
    METHODS round_price
      IMPORTING iv_amount        TYPE ty_amount
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS validate_line
      IMPORTING is_line         TYPE ty_line
      RETURNING VALUE(rv_valid) TYPE abap_bool.
    METHODS find_condition
      IMPORTING iv_cond_type        TYPE char4
                iv_category         TYPE char10 OPTIONAL
                iv_group            TYPE char2 OPTIONAL
                iv_quantity         TYPE i DEFAULT 0
      RETURNING VALUE(rs_condition) TYPE ty_condition.
    METHODS is_holiday_season
      RETURNING VALUE(rv_result) TYPE abap_bool.
    METHODS calc_freight
      IMPORTING is_result        TYPE ty_result
                iv_express       TYPE abap_bool
      RETURNING VALUE(rv_freight) TYPE ty_amount.
    METHODS calc_surcharge
      IMPORTING is_result          TYPE ty_result
      RETURNING VALUE(rv_surcharge) TYPE ty_amount.
    METHODS add_message
      IMPORTING iv_text TYPE csequence.
    METHODS build_line_text
      IMPORTING is_line        TYPE ty_line
      RETURNING VALUE(rv_text) TYPE string.
    METHODS check_stock
      IMPORTING is_line      TYPE ty_line
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS convert_to_eur
      IMPORTING iv_amount        TYPE ty_amount
                iv_currency      TYPE char5
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    METHODS legacy_rounding
      IMPORTING iv_amount        TYPE ty_amount
      RETURNING VALUE(rv_amount) TYPE ty_amount.
METHODS csv_amount
      IMPORTING iv_amount      TYPE ty_amount
      RETURNING VALUE(rv_text) TYPE string.
METHODS conditions_overlap
      IMPORTING is_first         TYPE ty_condition
                is_second        TYPE ty_condition
      RETURNING VALUE(rv_result) TYPE abap_bool.
METHODS describe_condition
      IMPORTING is_condition   TYPE ty_condition
      RETURNING VALUE(rv_text) TYPE string.
METHODS guess_category
      IMPORTING iv_description     TYPE csequence
      RETURNING VALUE(rv_category) TYPE char10.
ENDCLASS.

CLASS zcl_mono_demo_pricing_engine IMPLEMENTATION.
  METHOD constructor.
    mv_pricing_date = iv_pricing_date.
    mv_country = iv_country.
    mv_debug = abap_false.
  ENDMETHOD.

  METHOD set_conditions.
    mt_conditions = it_conditions.
    CLEAR mt_cache.
  ENDMETHOD.

  METHOD set_debug.
    mv_debug = iv_debug.
  ENDMETHOD.

  METHOD get_messages.
    rt_messages = mt_messages.
  ENDMETHOD.

  METHOD calculate_price.
    DATA lt_lines TYPE ty_lines.
    DATA ls_result TYPE ty_result.

    lt_lines = VALUE #( ( product_id = iv_product_id quantity = iv_quantity ) ).
    ls_result = calculate_order( it_lines = lt_lines iv_customer_id = iv_customer_id ).
    IF ls_result-blocked = abap_false AND iv_quantity > 0.
      rv_price = ls_result-net_total / iv_quantity.
    ENDIF.
  ENDMETHOD.

  METHOD simulate.
    DATA lt_saved TYPE string_table.
    DATA ls_result TYPE ty_result.

    lt_saved = mt_messages.
    ls_result = calculate_order( it_lines = it_lines iv_customer_id = iv_customer_id ).
    rv_total = ls_result-gross_total.
    mt_messages = lt_saved.
  ENDMETHOD.

  METHOD calculate_order.
    DATA ls_line TYPE ty_line.
    DATA lt_lines TYPE ty_lines.
    DATA lv_category TYPE char10.
    DATA lv_base TYPE ty_amount.
    DATA lv_price TYPE ty_amount.
    DATA lv_rate TYPE ty_rate.

    DATA lv_line_net TYPE ty_amount.
    DATA lv_line_list TYPE ty_amount.
    DATA lv_line_discount TYPE ty_amount.
    DATA lv_count_home TYPE i.
    DATA lv_count_office TYPE i.
    DATA lv_count_garden TYPE i.
    DATA lv_count_other TYPE i.
    DATA lv_total_qty TYPE i.
    DATA lv_rejected TYPE i.
    DATA lv_backorders TYPE i.
    DATA lv_text TYPE string.
    DATA lv_tmp TYPE ty_amount.
    DATA lv_index TYPE i.
    DATA lv_max_line TYPE ty_amount.
    DATA lv_max_product TYPE zmono_demo_product_id.

    CLEAR mt_messages.
    mv_promo_code = to_upper( iv_promo_code ).
    mv_customer_group = determine_customer_group( iv_customer_id ).
    mv_line_counter = 0.

    IF it_lines IS INITIAL.
      add_message( 'No lines to price' ).
      rs_result-blocked = abap_true.
      rs_result-messages = mt_messages.
      RETURN.
    ENDIF.

    IF mt_conditions IS INITIAL.
      load_default_conditions( ).
    ENDIF.

    lt_lines = it_lines.
    LOOP AT lt_lines INTO ls_line.
      lv_index = sy-tabix.
      mv_line_counter = mv_line_counter + 1.
      ls_line-customer_id = iv_customer_id.
      CLEAR: ls_line-discount, ls_line-net_price.

      IF validate_line( ls_line ) = abap_false.
        lv_rejected = lv_rejected + 1.
        ls_line-status = zcl_mono_demo_order_status=>status-cancelled.
        MODIFY lt_lines FROM ls_line INDEX lv_index.
        CONTINUE.
      ENDIF.

      lv_category = get_category( ls_line-product_id ).
      lv_base = get_base_price( ls_line-product_id ).
      IF lv_base <= 0.
        IF ls_line-list_price > 0.
          lv_base = ls_line-list_price.
          add_message( |Line { lv_index }: manual price { zcl_mono_demo_utils=>format_amount( lv_base ) }| ).
        ELSE.
          add_message( |Line { lv_index }: no price for { ls_line-product_id }| ).
          lv_rejected = lv_rejected + 1.
          ls_line-status = zcl_mono_demo_order_status=>status-cancelled.
          MODIFY lt_lines FROM ls_line INDEX lv_index.
          CONTINUE.
        ENDIF.
      ELSEIF ls_line-list_price > 0 AND ls_line-list_price <> lv_base.
        IF mv_customer_group = 'KA' OR mv_customer_group = 'VI'.
          IF ls_line-list_price < lv_base.
            add_message( |Line { lv_index }: agreed price { zcl_mono_demo_utils=>format_amount( ls_line-list_price ) } used| ).
            lv_base = ls_line-list_price.
          ENDIF.
        ELSE.
          add_message( |Line { lv_index }: manual price ignored| ).
        ENDIF.
      ENDIF.
      ls_line-list_price = lv_base.

      CASE lv_category.
        WHEN 'HOME'.
          lv_count_home = lv_count_home + ls_line-quantity.
        WHEN 'OFFICE'.
          lv_count_office = lv_count_office + ls_line-quantity.
        WHEN 'GARDEN'.
          lv_count_garden = lv_count_garden + ls_line-quantity.
        WHEN OTHERS.
          lv_count_other = lv_count_other + ls_line-quantity.
      ENDCASE.
      lv_total_qty = lv_total_qty + ls_line-quantity.

      lv_price = apply_volume_scale( iv_quantity = ls_line-quantity
                                     iv_price    = lv_base
                                     iv_category = lv_category ).
      lv_rate = determine_discount_rate( is_line     = ls_line
                                         iv_category = lv_category
                                         iv_group    = mv_customer_group ).
      IF lv_rate > 0.
        IF lv_rate > 50.
          add_message( |Line { lv_index }: discount rate { lv_rate } capped| ).
          lv_rate = 50.
        ENDIF.
        lv_price = lv_price - lv_price * lv_rate / 100.
      ENDIF.

      lv_price = apply_customer_discount( iv_amount = lv_price iv_group = mv_customer_group ).
      IF is_holiday_season( ) = abap_true.
        lv_price = apply_seasonal_discount( iv_amount = lv_price iv_category = lv_category ).
      ENDIF.
      IF mv_promo_code IS NOT INITIAL.
        lv_price = apply_promotion( iv_amount   = lv_price
                                    iv_category = lv_category
                                    iv_quantity = ls_line-quantity ).
      ENDIF.

      lv_price = cap_discount( iv_list = lv_base iv_net = lv_price ).
      lv_price = round_price( lv_price ).

      lv_line_list = lv_base * ls_line-quantity.
      lv_line_net = lv_price * ls_line-quantity.
      lv_line_discount = lv_line_list - lv_line_net.
      ls_line-discount = lv_line_discount.
      ls_line-net_price = lv_line_net.

      IF check_minimum_margin( ls_line ) = abap_false.
        IF mv_customer_group = 'VI'.
          add_message( |Line { lv_index }: margin below minimum accepted| ).
        ELSE.
          ls_line-net_price = lv_line_list * 80 / 100.
          ls_line-discount = lv_line_list - ls_line-net_price.
          add_message( |Line { lv_index }: margin corrected| ).
        ENDIF.
      ENDIF.

      IF check_stock( ls_line ) = abap_false.
        IF iv_express = abap_true.
          add_message( |Line { lv_index }: { ls_line-product_id } not available for express| ).
          ls_line-status = zcl_mono_demo_order_status=>status-cancelled.
          lv_rejected = lv_rejected + 1.
          MODIFY lt_lines FROM ls_line INDEX lv_index.
          CONTINUE.
        ELSE.
          add_message( |Line { lv_index }: { ls_line-product_id } on backorder| ).
          lv_backorders = lv_backorders + 1.
        ENDIF.
      ENDIF.

      IF ls_line-net_price > lv_max_line.
        lv_max_line = ls_line-net_price.
        lv_max_product = ls_line-product_id.
      ENDIF.

      ls_line-status = zcl_mono_demo_order_status=>status-new.
      MODIFY lt_lines FROM ls_line INDEX lv_index.
      IF mv_debug = abap_true.
        add_message( build_line_text( ls_line ) ).
      ENDIF.
    ENDLOOP.

    IF lv_count_home >= 3 AND lv_count_office >= 3.
      add_message( 'Mixed basket bonus applied' ).
      LOOP AT lt_lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
        lv_tmp = ls_line-net_price * 2 / 100.
        ls_line-net_price = ls_line-net_price - lv_tmp.
        ls_line-discount = ls_line-discount + lv_tmp.
        MODIFY lt_lines FROM ls_line.
      ENDLOOP.
    ELSEIF lv_count_home >= 10 OR lv_count_office >= 10.
      IF mv_customer_group <> 'PR'.
        add_message( 'Category volume bonus applied' ).
        LOOP AT lt_lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
          IF get_category( ls_line-product_id ) = 'HOME' AND lv_count_home >= 10.
            lv_tmp = ls_line-net_price / 100.
          ELSEIF get_category( ls_line-product_id ) = 'OFFICE' AND lv_count_office >= 10.
            lv_tmp = ls_line-net_price * 15 / 1000.
          ELSE.
            CONTINUE.
          ENDIF.
          ls_line-net_price = ls_line-net_price - lv_tmp.
          ls_line-discount = ls_line-discount + lv_tmp.
          MODIFY lt_lines FROM ls_line.
        ENDLOOP.
      ENDIF.
    ENDIF.

    IF lv_count_garden > 10 AND is_holiday_season( ) = abap_false.
      add_message( 'Garden volume outside season' ).
    ENDIF.
    IF lv_count_other > 0 AND lv_count_other = lv_total_qty.
      add_message( 'Only uncategorised products' ).
    ENDIF.

    apply_bundle_discount( CHANGING ct_lines = lt_lines ).

    rs_result-lines = lt_lines.
    LOOP AT lt_lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
      rs_result-net_total = rs_result-net_total + ls_line-net_price.
      rs_result-discount_total = rs_result-discount_total + ls_line-discount.
    ENDLOOP.

    IF lv_rejected > 0.
      IF lv_rejected = lines( lt_lines ).
        rs_result-blocked = abap_true.
        add_message( 'All lines rejected' ).
      ELSEIF lv_rejected * 2 > lines( lt_lines ).
        add_message( |{ lv_rejected } of { lines( lt_lines ) } lines rejected| ).
        IF mv_customer_group <> 'VI' AND mv_customer_group <> 'KA'.
          rs_result-blocked = abap_true.
        ENDIF.
      ELSE.
        add_message( |{ lv_rejected } lines rejected| ).
      ENDIF.
    ENDIF.

    IF lv_backorders > 0.
      IF lv_backorders = lines( lt_lines ) - lv_rejected.
        add_message( 'Complete order on backorder' ).
        IF iv_express = abap_false AND mv_customer_group = 'PR'.
          rs_result-blocked = abap_true.
        ENDIF.
      ENDIF.
    ENDIF.

    rs_result-freight = calc_freight( is_result = rs_result iv_express = iv_express ).
    rs_result-surcharge = calc_surcharge( rs_result ).
    apply_special_rules( CHANGING cs_result = rs_result ).

    lv_tmp = rs_result-net_total + rs_result-freight + rs_result-surcharge.
    rs_result-tax = zcl_mono_demo_utils=>calc_tax( iv_amount = lv_tmp iv_country = mv_country ).
    rs_result-gross_total = lv_tmp + rs_result-tax.

    IF rs_result-gross_total > 10000.
      IF mv_customer_group = 'PR'.
        rs_result-blocked = abap_true.
        add_message( 'Credit check required' ).
      ELSEIF mv_customer_group = 'BU' AND rs_result-gross_total > 50000.
        rs_result-blocked = abap_true.
        add_message( 'Credit check required' ).
      ENDIF.
    ENDIF.

    IF lv_total_qty > 500.
      add_message( |Large order: { lv_total_qty } pieces| ).
    ENDIF.
    IF lv_max_product IS NOT INITIAL AND mv_debug = abap_true.
      add_message( |Top line: { lv_max_product } { zcl_mono_demo_utils=>format_amount( lv_max_line ) }| ).
    ENDIF.

    zcl_mono_demo_utils=>log( |Order priced: { zcl_mono_demo_utils=>format_amount( rs_result-gross_total ) }| ).
    rs_result-messages = mt_messages.
  ENDMETHOD.

  METHOD determine_discount_rate.
    DATA ls_cond TYPE ty_condition.
    DATA lv_month TYPE n LENGTH 2.
    DATA lv_weekday TYPE i.
    DATA lv_fixed_rate TYPE ty_rate.

    lv_month = mv_pricing_date+4(2).

    CASE iv_group.
      WHEN 'VI'.
        CASE iv_category.
          WHEN 'HOME'.
            IF is_line-quantity >= 50.
              rv_rate = 18.
            ELSEIF is_line-quantity >= 20.
              rv_rate = 14.
            ELSEIF is_line-quantity >= 5.
              rv_rate = 10.
            ELSE.
              rv_rate = 8.
            ENDIF.
          WHEN 'OFFICE'.
            IF is_line-quantity >= 100.
              rv_rate = 22.
            ELSEIF is_line-quantity >= 25.
              IF lv_month = '01' OR lv_month = '02'.
                rv_rate = 18.
              ELSE.
                rv_rate = 15.
              ENDIF.
            ELSE.
              rv_rate = 9.
            ENDIF.
          WHEN 'GARDEN'.
            IF lv_month BETWEEN '03' AND '06'.
              IF is_line-quantity >= 10.
                rv_rate = 12.
              ELSE.
                rv_rate = 6.
              ENDIF.
            ELSE.
              IF is_line-quantity >= 10.
                rv_rate = 20.
              ELSE.
                rv_rate = 15.
              ENDIF.
            ENDIF.
          WHEN OTHERS.
            rv_rate = 5.
        ENDCASE.
      WHEN 'KA'.
        CASE iv_category.
          WHEN 'HOME' OR 'OFFICE'.
            IF is_line-quantity >= 200.
              rv_rate = 25.
            ELSEIF is_line-quantity >= 100.
              rv_rate = 20.
            ELSEIF is_line-quantity >= 50.
              IF is_line-list_price > 100.
                rv_rate = 17.
              ELSE.
                rv_rate = 15.
              ENDIF.
            ELSE.
              rv_rate = 10.
            ENDIF.
          WHEN 'GARDEN'.
            IF lv_month BETWEEN '03' AND '06'.
              rv_rate = 8.
            ELSEIF lv_month BETWEEN '07' AND '08'.
              IF is_line-quantity >= 50.
                rv_rate = 18.
              ELSE.
                rv_rate = 12.
              ENDIF.
            ELSE.
              rv_rate = 22.
            ENDIF.
          WHEN OTHERS.
            IF is_line-quantity >= 100.
              rv_rate = 12.
            ELSE.
              rv_rate = 7.
            ENDIF.
        ENDCASE.
      WHEN 'RE'.
        IF is_line-quantity >= 100.
          rv_rate = 15.
        ELSEIF is_line-quantity >= 20.
          IF iv_category = 'OFFICE'.
            rv_rate = 10.
          ELSEIF iv_category = 'HOME'.
            rv_rate = 8.
          ELSE.
            rv_rate = 5.
          ENDIF.
        ELSE.
          rv_rate = 3.
        ENDIF.
      WHEN 'BU'.
        IF is_line-quantity >= 50.
          rv_rate = 6.
        ELSEIF is_line-quantity >= 10.
          rv_rate = 3.
        ENDIF.
      WHEN 'PR'.
        IF lv_month = '11' OR lv_month = '12'.
          IF iv_category = 'HOME'.
            rv_rate = 5.
          ENDIF.
        ENDIF.
      WHEN OTHERS.
        rv_rate = 0.
    ENDCASE.

    LOOP AT mt_conditions INTO ls_cond WHERE cond_type = c_cond-category.
      IF ls_cond-category = iv_category OR ls_cond-category IS INITIAL.
        IF ls_cond-customer_group = iv_group OR ls_cond-customer_group IS INITIAL.
          IF is_line-quantity >= ls_cond-min_quantity.
            IF mv_pricing_date BETWEEN ls_cond-valid_from AND ls_cond-valid_to.
              IF ls_cond-is_percent = abap_true.
                IF ls_cond-value > rv_rate.
                  rv_rate = ls_cond-value.
                ENDIF.
              ELSE.
                IF is_line-list_price > 0.
                  lv_fixed_rate = ls_cond-value * 100 / is_line-list_price.
                  IF lv_fixed_rate > rv_rate.
                    rv_rate = lv_fixed_rate.
                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF mv_customer_discount > 0.
      IF iv_group = 'VI' OR iv_group = 'KA'.
        IF mv_customer_discount > rv_rate.
          rv_rate = mv_customer_discount.
        ENDIF.
      ELSE.
        rv_rate = rv_rate + mv_customer_discount / 4.
      ENDIF.
    ENDIF.

    IF rv_rate < 0.
      rv_rate = 0.
    ENDIF.
  ENDMETHOD.

  METHOD determine_customer_group.
    DATA ls_customer TYPE scustom.

    ls_customer = zcl_mono_demo_utils=>get_customer( iv_customer_id ).
    CLEAR mv_customer_discount.
    IF ls_customer IS INITIAL.
      rv_group = 'PR'.
      RETURN.
    ENDIF.
    mv_customer_discount = ls_customer-discount.
    IF ls_customer-custtype = 'B'.
      IF ls_customer-discount >= 20.
        rv_group = 'KA'.
      ELSEIF ls_customer-discount >= 10.
        rv_group = 'RE'.
      ELSE.
        rv_group = 'BU'.
      ENDIF.
    ELSE.
      IF ls_customer-discount >= 15.
        rv_group = 'VI'.
      ELSE.
        rv_group = 'PR'.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_base_price.
    DATA ls_cache TYPE ty_cache.
    DATA ls_product TYPE zmono_demo_prod.

    READ TABLE mt_cache INTO ls_cache WITH TABLE KEY product_id = iv_product_id.
    IF sy-subrc = 0.
      rv_price = ls_cache-price.
      RETURN.
    ENDIF.
    ls_product = zcl_mono_demo_utils=>get_product( iv_product_id ).
    IF ls_product IS INITIAL.
      RETURN.
    ENDIF.
    IF ls_product-active = abap_false.
      add_message( |Product { iv_product_id } inactive| ).
      RETURN.
    ENDIF.
    rv_price = ls_product-list_price.
    INSERT VALUE #( product_id = iv_product_id price = rv_price category = ls_product-category ) INTO TABLE mt_cache.
  ENDMETHOD.

  METHOD get_category.
    DATA ls_cache TYPE ty_cache.
    DATA ls_product TYPE zmono_demo_prod.

    READ TABLE mt_cache INTO ls_cache WITH TABLE KEY product_id = iv_product_id.
    IF sy-subrc = 0.
      rv_category = ls_cache-category.
      RETURN.
    ENDIF.
    ls_product = zcl_mono_demo_utils=>get_product( iv_product_id ).
    rv_category = ls_product-category.
  ENDMETHOD.

  METHOD apply_volume_scale.
    DATA ls_cond TYPE ty_condition.

    rv_price = iv_price.
    ls_cond = find_condition( iv_cond_type = c_cond-volume
                              iv_category  = iv_category
                              iv_quantity  = iv_quantity ).
    IF ls_cond IS NOT INITIAL.
      IF ls_cond-is_percent = abap_true.
        rv_price = iv_price - iv_price * ls_cond-value / 100.
      ELSE.
        rv_price = iv_price - ls_cond-value.
      ENDIF.
    ELSE.
      IF iv_quantity >= 100.
        rv_price = iv_price * 90 / 100.
      ELSEIF iv_quantity >= 50.
        rv_price = iv_price * 95 / 100.
      ELSEIF iv_quantity >= 10.
        rv_price = iv_price * 98 / 100.
      ENDIF.
    ENDIF.
    IF rv_price < 0.
      rv_price = 0.
    ENDIF.
  ENDMETHOD.

  METHOD apply_customer_discount.
    DATA ls_cond TYPE ty_condition.

    rv_amount = iv_amount.
    ls_cond = find_condition( iv_cond_type = c_cond-customer iv_group = iv_group ).
    IF ls_cond IS NOT INITIAL.
      rv_amount = rv_amount - rv_amount * ls_cond-value / 100.
    ENDIF.
    IF mv_customer_discount > 0 AND iv_group <> 'VI'.
      rv_amount = rv_amount - rv_amount * mv_customer_discount / 200.
    ENDIF.
  ENDMETHOD.

  METHOD apply_seasonal_discount.
    DATA ls_cond TYPE ty_condition.

    rv_amount = iv_amount.
    ls_cond = find_condition( iv_cond_type = c_cond-season iv_category = iv_category ).
    IF ls_cond IS NOT INITIAL.
      rv_amount = rv_amount - rv_amount * ls_cond-value / 100.
      RETURN.
    ENDIF.
    CASE iv_category.
      WHEN 'HOME'.
        rv_amount = rv_amount * 95 / 100.
      WHEN 'GARDEN'.
        rv_amount = rv_amount * 85 / 100.
      WHEN OTHERS.
        rv_amount = rv_amount * 98 / 100.
    ENDCASE.
  ENDMETHOD.

  METHOD apply_promotion.
    DATA ls_cond TYPE ty_condition.

    rv_amount = iv_amount.
    CASE mv_promo_code.
      WHEN 'WELCOME10'.
        IF mv_customer_group = 'PR'.
          rv_amount = rv_amount * 90 / 100.
        ELSE.
          add_message( 'WELCOME10 only for private customers' ).
        ENDIF.
      WHEN 'SPRING'.
        IF iv_category = 'GARDEN'.
          rv_amount = rv_amount * 85 / 100.
        ENDIF.
      WHEN 'BULK'.
        IF iv_quantity >= 20.
          rv_amount = rv_amount * 93 / 100.
        ENDIF.
      WHEN 'FREESHIP'.
        RETURN.
      WHEN OTHERS.
        ls_cond = find_condition( iv_cond_type = c_cond-promotion iv_category = iv_category iv_quantity = iv_quantity ).
        IF ls_cond IS INITIAL.
          add_message( |Unknown promotion { mv_promo_code }| ).
        ELSEIF ls_cond-is_percent = abap_true.
          rv_amount = rv_amount - rv_amount * ls_cond-value / 100.
        ELSE.
          rv_amount = rv_amount - ls_cond-value.
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD apply_bundle_discount.
    DATA ls_line TYPE ty_line.
    DATA ls_other TYPE ty_line.
    DATA lv_tmp TYPE ty_amount.
    DATA lv_found TYPE abap_bool.

    LOOP AT ct_lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
      lv_found = abap_false.
      LOOP AT ct_lines INTO ls_other WHERE status = zcl_mono_demo_order_status=>status-new.
        IF ls_other-product_id = ls_line-product_id.
          CONTINUE.
        ENDIF.
        IF ls_line-product_id(2) = ls_other-product_id(2) AND ls_other-quantity >= ls_line-quantity.
          lv_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_found = abap_true.
        lv_tmp = ls_line-net_price * 3 / 100.
        ls_line-net_price = ls_line-net_price - lv_tmp.
        ls_line-discount = ls_line-discount + lv_tmp.
        MODIFY ct_lines FROM ls_line.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD apply_special_rules.
    DATA ls_line TYPE ty_line.
    DATA lv_weekday TYPE i.
    DATA lv_day TYPE n LENGTH 2.
    DATA lv_month TYPE n LENGTH 2.
    DATA lv_bonus TYPE ty_amount.
    DATA lv_items TYPE i.
    DATA lv_distinct TYPE i.
    DATA lv_base_date TYPE d VALUE '19000101'.
    DATA lt_products TYPE SORTED TABLE OF zmono_demo_product_id WITH UNIQUE KEY table_line.

    lv_day = mv_pricing_date+6(2).
    lv_month = mv_pricing_date+4(2).
    lv_weekday = ( mv_pricing_date - lv_base_date ) MOD 7.

    LOOP AT cs_result-lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
      lv_items = lv_items + ls_line-quantity.
      INSERT ls_line-product_id INTO TABLE lt_products.
    ENDLOOP.
    lv_distinct = lines( lt_products ).

    CASE mv_country.
      WHEN 'DE' OR 'AT'.
        IF cs_result-net_total > 1000.
          IF lv_weekday = 5 OR lv_weekday = 6.
            lv_bonus = cs_result-net_total * 3 / 100.
            add_message( 'Weekend bonus' ).
          ELSEIF lv_day = '01'.
            lv_bonus = 25.
          ENDIF.
        ELSEIF cs_result-net_total > 500.
          IF lv_distinct >= 4.
            lv_bonus = 10.
          ENDIF.
        ENDIF.
      WHEN 'CH'.
        cs_result-surcharge = cs_result-surcharge + 15.
        IF cs_result-net_total > 2000.
          cs_result-freight = 0.
        ENDIF.
      WHEN 'FR' OR 'IT' OR 'ES'.
        IF lv_distinct >= 5.
          lv_bonus = 20.
        ELSEIF lv_distinct >= 3 AND lv_month = '09'.
          lv_bonus = 10.
        ENDIF.
      WHEN OTHERS.
        IF mv_customer_group = 'KA'.
          cs_result-freight = cs_result-freight / 2.
        ELSE.
          cs_result-surcharge = cs_result-surcharge + 30.
        ENDIF.
    ENDCASE.

    CASE mv_customer_group.
      WHEN 'VI'.
        IF lv_items > 20.
          lv_bonus = lv_bonus + 10.
        ENDIF.
        cs_result-freight = 0.
      WHEN 'KA'.
        IF lv_month = '12'.
          lv_bonus = lv_bonus + cs_result-net_total / 100.
        ENDIF.
      WHEN 'PR'.
        IF lv_items = 1 AND cs_result-net_total < 20.
          cs_result-surcharge = cs_result-surcharge + '2.50'.
          add_message( 'Small order surcharge' ).
        ENDIF.
      WHEN OTHERS.
        IF lv_items > 100.
          lv_bonus = lv_bonus + 5.
        ENDIF.
    ENDCASE.

    IF mv_promo_code = 'FREESHIP'.
      IF cs_result-net_total >= 50.
        cs_result-freight = 0.
      ELSE.
        add_message( 'FREESHIP requires 50 EUR' ).
      ENDIF.
    ENDIF.

    IF lv_bonus > 0.
      IF lv_bonus > cs_result-net_total / 10.
        lv_bonus = cs_result-net_total / 10.
      ENDIF.
      cs_result-net_total = cs_result-net_total - lv_bonus.
      cs_result-discount_total = cs_result-discount_total + lv_bonus.
      add_message( |Bonus { zcl_mono_demo_utils=>format_amount( lv_bonus ) }| ).
    ENDIF.
    IF cs_result-freight < 0.
      cs_result-freight = 0.
    ENDIF.
  ENDMETHOD.

  METHOD check_minimum_margin.
    DATA lv_min TYPE ty_amount.

    lv_min = is_line-list_price * is_line-quantity * 60 / 100.
    rv_ok = xsdbool( is_line-net_price >= lv_min ).
  ENDMETHOD.

  METHOD cap_discount.
    DATA lv_floor TYPE ty_amount.

    lv_floor = iv_list * 50 / 100.
    IF iv_net < lv_floor.
      rv_net = lv_floor.
    ELSE.
      rv_net = iv_net.
    ENDIF.
  ENDMETHOD.

  METHOD round_price.
    IF mv_country = 'CH'.
      rv_amount = zcl_mono_demo_utils=>round_amount( iv_amount ).
    ELSE.
      rv_amount = zcl_mono_demo_utils=>round_amount( iv_amount = iv_amount iv_step = '0.01' ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_line.
    rv_valid = abap_true.
    IF is_line-product_id IS INITIAL.
      add_message( |Line { mv_line_counter }: product missing| ).
      rv_valid = abap_false.
    ELSEIF is_line-quantity <= 0.
      add_message( |Line { mv_line_counter }: quantity must be positive| ).
      rv_valid = abap_false.
    ELSEIF is_line-quantity > 9999.
      add_message( |Line { mv_line_counter }: quantity too large| ).
      rv_valid = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD find_condition.
    DATA ls_cond TYPE ty_condition.

    LOOP AT mt_conditions INTO ls_cond WHERE cond_type = iv_cond_type.
      IF iv_category IS NOT INITIAL AND ls_cond-category IS NOT INITIAL AND ls_cond-category <> iv_category.
        CONTINUE.
      ENDIF.
      IF iv_group IS NOT INITIAL AND ls_cond-customer_group IS NOT INITIAL AND ls_cond-customer_group <> iv_group.
        CONTINUE.
      ENDIF.
      IF ls_cond-min_quantity > iv_quantity.
        CONTINUE.
      ENDIF.
      IF mv_pricing_date < ls_cond-valid_from OR mv_pricing_date > ls_cond-valid_to.
        CONTINUE.
      ENDIF.
      IF ls_cond-min_quantity >= rs_condition-min_quantity.
        rs_condition = ls_cond.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_holiday_season.
    DATA lv_month TYPE n LENGTH 2.
    DATA lv_day TYPE n LENGTH 2.

    lv_month = mv_pricing_date+4(2).
    lv_day = mv_pricing_date+6(2).
    IF lv_month = '12' AND lv_day <= '24'.
      rv_result = abap_true.
    ELSEIF lv_month = '11' AND lv_day >= '20'.
      rv_result = abap_true.
    ELSE.
      rv_result = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD calc_freight.
    DATA ls_line TYPE ty_line.
    DATA ls_cond TYPE ty_condition.
    DATA lv_items TYPE i.

    LOOP AT is_result-lines INTO ls_line WHERE status = zcl_mono_demo_order_status=>status-new.
      lv_items = lv_items + ls_line-quantity.
    ENDLOOP.
    ls_cond = find_condition( iv_cond_type = c_cond-freight iv_quantity = lv_items ).
    IF ls_cond IS NOT INITIAL.
      rv_freight = ls_cond-value.
    ELSEIF is_result-net_total >= 150.
      rv_freight = 0.
    ELSEIF lv_items > 20.
      rv_freight = '14.90'.
    ELSE.
      rv_freight = '4.90'.
    ENDIF.
    IF iv_express = abap_true.
      rv_freight = rv_freight + '9.90'.
    ENDIF.
  ENDMETHOD.

  METHOD calc_surcharge.
    CASE mv_country.
      WHEN 'DE'.
        rv_surcharge = 0.
      WHEN 'AT' OR 'NL' OR 'BE'.
        rv_surcharge = '3.00'.
      WHEN 'CH' OR 'NO'.
        rv_surcharge = '12.00'.
      WHEN OTHERS.
        rv_surcharge = '7.50'.
    ENDCASE.
    IF is_result-net_total > 5000.
      rv_surcharge = 0.
    ENDIF.
  ENDMETHOD.

  METHOD add_message.
    INSERT CONV string( iv_text ) INTO TABLE mt_messages.
  ENDMETHOD.

  METHOD build_line_text.
    rv_text = |{ is_line-product_id } { is_line-quantity } x { zcl_mono_demo_utils=>format_amount( is_line-list_price ) }| &&
              | net { zcl_mono_demo_utils=>format_amount( is_line-net_price ) }|.
  ENDMETHOD.

  METHOD check_stock.
    rv_ok = xsdbool( zcl_mono_demo_utils=>get_available_stock( is_line-product_id ) >= is_line-quantity ).
  ENDMETHOD.

  METHOD convert_to_eur.
    CASE iv_currency.
      WHEN 'USD'.
        rv_amount = iv_amount * '0.92'.
      WHEN 'GBP'.
        rv_amount = iv_amount * '1.17'.
      WHEN 'CHF'.
        rv_amount = iv_amount * '1.04'.
      WHEN OTHERS.
        rv_amount = iv_amount.
    ENDCASE.
  ENDMETHOD.

  METHOD legacy_rounding.
    DATA lv_cents TYPE i.

    lv_cents = iv_amount * 100.
    lv_cents = lv_cents - lv_cents MOD 5.
    rv_amount = lv_cents / 100.
  ENDMETHOD.

  METHOD load_default_conditions.
    mt_conditions = VALUE #(
      ( cond_type = c_cond-volume   category = 'HOME'   min_quantity = 10  value = 2  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-volume   category = 'HOME'   min_quantity = 50  value = 5  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-volume   category = 'HOME'   min_quantity = 100 value = 8  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-volume   category = 'OFFICE' min_quantity = 20  value = 3  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-volume   category = 'OFFICE' min_quantity = 100 value = 7  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-volume   category = 'GARDEN' min_quantity = 25  value = 4  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-customer customer_group = 'KA' value = 4 is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-customer customer_group = 'RE' value = 2 is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-customer customer_group = 'VI' value = 3 is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-category category = 'OFFICE' customer_group = 'BU' min_quantity = 30 value = 7 is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-category category = 'HOME' min_quantity = 200 value = 50 is_percent = abap_false valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-season   category = 'GARDEN' value = 12 is_percent = abap_true valid_from = '20251101' valid_to = '20260228' )
      ( cond_type = c_cond-season   category = 'HOME'   value = 6  is_percent = abap_true valid_from = '20251120' valid_to = '20251224' )
      ( cond_type = c_cond-promotion category = 'HOME'  value = 5  is_percent = abap_true valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-freight  min_quantity = 0   value = '4.90'  valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-freight  min_quantity = 21  value = '14.90' valid_from = '20250101' valid_to = '20991231' )
      ( cond_type = c_cond-freight  min_quantity = 100 value = '39.00' valid_from = '20250101' valid_to = '20991231' ) ).
  ENDMETHOD.

  METHOD export_price_list.
    DATA lt_products TYPE STANDARD TABLE OF zmono_demo_prod.
    DATA ls_product TYPE zmono_demo_prod.
    DATA ls_line TYPE ty_line.
    DATA ls_cond TYPE ty_condition.
    DATA lv_row TYPE string.
    DATA lv_group TYPE char2.
    DATA lv_price TYPE ty_amount.
    DATA lv_price_10 TYPE ty_amount.
    DATA lv_price_50 TYPE ty_amount.
    DATA lv_price_100 TYPE ty_amount.
    DATA lv_rate TYPE ty_rate.
    DATA lv_stock TYPE i.
    DATA lv_availability TYPE string.
    DATA lv_season TYPE string.
    DATA lv_note TYPE string.
    DATA lv_skipped TYPE i.
    DATA lv_exported TYPE i.
    DATA lv_old_category TYPE char10.

    IF mt_conditions IS INITIAL.
      load_default_conditions( ).
    ENDIF.

    IF iv_customer_id IS NOT INITIAL.
      lv_group = determine_customer_group( iv_customer_id ).
    ELSE.
      lv_group = 'PR'.
      CLEAR mv_customer_discount.
    ENDIF.

    IF iv_category IS INITIAL.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products ORDER BY category product_id.
    ELSE.
      SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE category = iv_category ORDER BY product_id.
    ENDIF.

    APPEND |Product{ iv_separator }Description{ iv_separator }Category{ iv_separator }List{ iv_separator }| &&
           |Net 1{ iv_separator }Net 10{ iv_separator }Net 50{ iv_separator }Net 100{ iv_separator }| &&
           |Stock{ iv_separator }Season{ iv_separator }Note| TO rt_csv.

    LOOP AT lt_products INTO ls_product.
      CLEAR: lv_note, lv_season, lv_availability.

      IF ls_product-active = abap_false.
        IF mv_debug = abap_true.
          lv_note = 'inactive'.
        ELSE.
          lv_skipped = lv_skipped + 1.
          CONTINUE.
        ENDIF.
      ENDIF.

      IF ls_product-list_price <= 0.
        lv_skipped = lv_skipped + 1.
        add_message( |Export: { ls_product-product_id } without list price| ).
        CONTINUE.
      ENDIF.

      IF ls_product-category <> lv_old_category.
        lv_old_category = ls_product-category.
        IF lv_exported > 0.
          APPEND `` TO rt_csv.
        ENDIF.
      ENDIF.

      CLEAR ls_line.
      ls_line-product_id = ls_product-product_id.
      ls_line-list_price = ls_product-list_price.
      ls_line-customer_id = iv_customer_id.

      ls_line-quantity = 1.
      lv_rate = determine_discount_rate( is_line = ls_line iv_category = ls_product-category iv_group = lv_group ).
      lv_price = apply_volume_scale( iv_quantity = 1 iv_price = ls_product-list_price iv_category = ls_product-category ).
      lv_price = lv_price - lv_price * lv_rate / 100.
      lv_price = apply_customer_discount( iv_amount = lv_price iv_group = lv_group ).
      lv_price = round_price( cap_discount( iv_list = ls_product-list_price iv_net = lv_price ) ).

      ls_line-quantity = 10.
      lv_rate = determine_discount_rate( is_line = ls_line iv_category = ls_product-category iv_group = lv_group ).
      lv_price_10 = apply_volume_scale( iv_quantity = 10 iv_price = ls_product-list_price iv_category = ls_product-category ).
      lv_price_10 = lv_price_10 - lv_price_10 * lv_rate / 100.
      lv_price_10 = apply_customer_discount( iv_amount = lv_price_10 iv_group = lv_group ).
      lv_price_10 = round_price( cap_discount( iv_list = ls_product-list_price iv_net = lv_price_10 ) ).

      ls_line-quantity = 50.
      lv_rate = determine_discount_rate( is_line = ls_line iv_category = ls_product-category iv_group = lv_group ).
      lv_price_50 = apply_volume_scale( iv_quantity = 50 iv_price = ls_product-list_price iv_category = ls_product-category ).
      lv_price_50 = lv_price_50 - lv_price_50 * lv_rate / 100.
      lv_price_50 = apply_customer_discount( iv_amount = lv_price_50 iv_group = lv_group ).
      lv_price_50 = round_price( cap_discount( iv_list = ls_product-list_price iv_net = lv_price_50 ) ).

      ls_line-quantity = 100.
      lv_rate = determine_discount_rate( is_line = ls_line iv_category = ls_product-category iv_group = lv_group ).
      lv_price_100 = apply_volume_scale( iv_quantity = 100 iv_price = ls_product-list_price iv_category = ls_product-category ).
      lv_price_100 = lv_price_100 - lv_price_100 * lv_rate / 100.
      lv_price_100 = apply_customer_discount( iv_amount = lv_price_100 iv_group = lv_group ).
      lv_price_100 = round_price( cap_discount( iv_list = ls_product-list_price iv_net = lv_price_100 ) ).

      IF is_holiday_season( ) = abap_true.
        ls_cond = find_condition( iv_cond_type = c_cond-season iv_category = ls_product-category ).
        IF ls_cond IS NOT INITIAL.
          lv_season = |-{ ls_cond-value }%|.
        ELSE.
          CASE ls_product-category.
            WHEN 'HOME'.
              lv_season = '-5%'.
            WHEN 'GARDEN'.
              lv_season = '-15%'.
            WHEN OTHERS.
              lv_season = '-2%'.
          ENDCASE.
        ENDIF.
      ENDIF.

      lv_stock = zcl_mono_demo_utils=>get_available_stock( ls_product-product_id ).
      IF lv_stock = 0.
        lv_availability = 'out of stock'.
        IF lv_note IS INITIAL.
          lv_note = 'on request'.
        ENDIF.
      ELSEIF lv_stock < 10.
        lv_availability = |{ lv_stock } (low)|.
      ELSEIF lv_stock < 100.
        lv_availability = |{ lv_stock }|.
      ELSE.
        lv_availability = '100+'.
      ENDIF.

      IF lv_price_100 < ls_product-list_price * 60 / 100.
        IF lv_note IS INITIAL.
          lv_note = 'check margin'.
        ELSE.
          lv_note = |{ lv_note }, check margin|.
        ENDIF.
      ENDIF.
      IF lv_price_10 = lv_price AND lv_price_100 = lv_price.
        IF lv_note IS INITIAL.
          lv_note = 'no scale'.
        ENDIF.
      ENDIF.

      lv_row = |{ ls_product-product_id }{ iv_separator }{ ls_product-description }{ iv_separator }| &&
               |{ ls_product-category }{ iv_separator }{ csv_amount( ls_product-list_price ) }{ iv_separator }| &&
               |{ csv_amount( lv_price ) }{ iv_separator }{ csv_amount( lv_price_10 ) }{ iv_separator }| &&
               |{ csv_amount( lv_price_50 ) }{ iv_separator }{ csv_amount( lv_price_100 ) }{ iv_separator }| &&
               |{ lv_availability }{ iv_separator }{ lv_season }{ iv_separator }{ lv_note }|.
      APPEND lv_row TO rt_csv.
      lv_exported = lv_exported + 1.
    ENDLOOP.

    APPEND `` TO rt_csv.
    APPEND |{ lv_exported } products exported, { lv_skipped } skipped| TO rt_csv.
    IF iv_customer_id IS NOT INITIAL.
      APPEND |Prices for { zcl_mono_demo_utils=>get_customer_name( iv_customer_id ) } (group { lv_group })| TO rt_csv.
    ENDIF.
    APPEND |Created { zcl_mono_demo_utils=>format_date( sy-datum ) } by { sy-uname }| TO rt_csv.
    zcl_mono_demo_utils=>log( |Price list exported: { lv_exported } rows| ).
  ENDMETHOD.

  METHOD check_consistency.
    DATA lt_products TYPE STANDARD TABLE OF zmono_demo_prod.
    DATA ls_product TYPE zmono_demo_prod.
    DATA lt_stock TYPE STANDARD TABLE OF zmono_demo_stck.
    DATA ls_stock TYPE zmono_demo_stck.
    DATA ls_cond TYPE ty_condition.
    DATA ls_other TYPE ty_condition.
    DATA lv_index TYPE i.
    DATA lv_found TYPE abap_bool.
    DATA lv_categories TYPE string.
    DATA lv_count TYPE i.

    IF mt_conditions IS INITIAL.
      load_default_conditions( ).
    ENDIF.

    LOOP AT mt_conditions INTO ls_cond.
      lv_index = sy-tabix.
      IF ls_cond-valid_from > ls_cond-valid_to.
        APPEND |Condition { lv_index }: validity reversed ({ describe_condition( ls_cond ) })| TO rt_issues.
      ENDIF.
      IF ls_cond-is_percent = abap_true.
        IF ls_cond-value > 50.
          APPEND |Condition { lv_index }: { ls_cond-value }% exceeds cap| TO rt_issues.
        ELSEIF ls_cond-value <= 0.
          APPEND |Condition { lv_index }: zero percentage| TO rt_issues.
        ENDIF.
      ELSE.
        IF ls_cond-value <= 0.
          APPEND |Condition { lv_index }: zero amount| TO rt_issues.
        ENDIF.
      ENDIF.
      CASE ls_cond-cond_type.
        WHEN c_cond-volume.
          IF ls_cond-min_quantity <= 1.
            APPEND |Condition { lv_index }: volume scale without quantity| TO rt_issues.
          ENDIF.
        WHEN c_cond-customer.
          IF ls_cond-customer_group IS INITIAL.
            APPEND |Condition { lv_index }: customer condition without group| TO rt_issues.
          ELSEIF ls_cond-customer_group <> 'VI' AND ls_cond-customer_group <> 'KA'
             AND ls_cond-customer_group <> 'RE' AND ls_cond-customer_group <> 'BU'
             AND ls_cond-customer_group <> 'PR'.
            APPEND |Condition { lv_index }: unknown group { ls_cond-customer_group }| TO rt_issues.
          ENDIF.
        WHEN c_cond-season.
          IF ls_cond-valid_to - ls_cond-valid_from > 120.
            APPEND |Condition { lv_index }: season longer than 120 days| TO rt_issues.
          ENDIF.
        WHEN c_cond-freight.
          IF ls_cond-is_percent = abap_true.
            APPEND |Condition { lv_index }: freight must be an amount| TO rt_issues.
          ENDIF.
        WHEN c_cond-category OR c_cond-promotion.
          IF ls_cond-category IS INITIAL AND ls_cond-customer_group IS INITIAL.
            APPEND |Condition { lv_index }: applies to everything| TO rt_issues.
          ENDIF.
        WHEN OTHERS.
          APPEND |Condition { lv_index }: unknown type { ls_cond-cond_type }| TO rt_issues.
      ENDCASE.

      LOOP AT mt_conditions INTO ls_other FROM lv_index + 1.
        IF conditions_overlap( is_first = ls_cond is_second = ls_other ) = abap_true.
          APPEND |Overlap: { describe_condition( ls_cond ) } / { describe_condition( ls_other ) }| TO rt_issues.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    SELECT * FROM zmono_demo_prod INTO TABLE lt_products.
    SELECT * FROM zmono_demo_stck INTO TABLE lt_stock.

    LOOP AT lt_products INTO ls_product.
      IF ls_product-category IS INITIAL.
        APPEND |Product { ls_product-product_id }: no category, guess { guess_category( ls_product-description ) }| TO rt_issues.
      ELSEIF ls_product-category <> 'HOME' AND ls_product-category <> 'OFFICE' AND ls_product-category <> 'GARDEN'.
        IF lv_categories NS ls_product-category.
          lv_categories = |{ lv_categories } { ls_product-category }|.
        ENDIF.
      ENDIF.
      IF ls_product-active = abap_true.
        IF ls_product-list_price <= 0.
          APPEND |Product { ls_product-product_id }: active without price| TO rt_issues.
        ENDIF.
        lv_found = abap_false.
        LOOP AT lt_stock INTO ls_stock WHERE product_id = ls_product-product_id.
          lv_found = abap_true.
          IF ls_stock-reserved > ls_stock-quantity.
            APPEND |Stock { ls_product-product_id }/{ ls_stock-warehouse }: reserved exceeds quantity| TO rt_issues.
          ENDIF.
          IF ls_stock-quantity < 0.
            APPEND |Stock { ls_product-product_id }/{ ls_stock-warehouse }: negative| TO rt_issues.
          ENDIF.
        ENDLOOP.
        IF lv_found = abap_false.
          APPEND |Product { ls_product-product_id }: active without stock record| TO rt_issues.
        ENDIF.
      ELSE.
        LOOP AT lt_stock INTO ls_stock WHERE product_id = ls_product-product_id AND quantity > 0.
          APPEND |Product { ls_product-product_id }: inactive with stock in { ls_stock-warehouse }| TO rt_issues.
        ENDLOOP.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_stock INTO ls_stock.
      READ TABLE lt_products WITH KEY product_id = ls_stock-product_id TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        APPEND |Stock record for unknown product { ls_stock-product_id }| TO rt_issues.
      ENDIF.
    ENDLOOP.

    IF lv_categories IS NOT INITIAL.
      APPEND |Categories without pricing rules:{ lv_categories }| TO rt_issues.
    ENDIF.

    lv_count = lines( rt_issues ).
    IF lv_count = 0.
      zcl_mono_demo_utils=>log( 'Pricing data consistent' ).
    ELSE.
      zcl_mono_demo_utils=>log( |Pricing data: { lv_count } issues| ).
    ENDIF.
  ENDMETHOD.

  METHOD recalculate_line.
    DATA ls_line TYPE ty_line.
    DATA lv_index TYPE i.
    DATA lv_category TYPE char10.
    DATA lv_price TYPE ty_amount.
    DATA lv_rate TYPE ty_rate.
    DATA lv_old_net TYPE ty_amount.
    DATA lv_tmp TYPE ty_amount.

    READ TABLE cs_result-lines INTO ls_line WITH KEY product_id = iv_product_id.
    IF sy-subrc <> 0.
      add_message( |Recalculation: { iv_product_id } not in order| ).
      RETURN.
    ENDIF.
    lv_index = sy-tabix.
    lv_old_net = ls_line-net_price.

    IF iv_new_quantity <= 0.
      ls_line-status = zcl_mono_demo_order_status=>status-cancelled.
      IF ls_line-status <> zcl_mono_demo_order_status=>status-cancelled.
        cs_result-net_total = cs_result-net_total - lv_old_net.
      ENDIF.
      cs_result-net_total = cs_result-net_total - lv_old_net.
      cs_result-discount_total = cs_result-discount_total - ls_line-discount.
      CLEAR: ls_line-net_price, ls_line-discount.
      MODIFY cs_result-lines FROM ls_line INDEX lv_index.
    ELSE.
      ls_line-quantity = iv_new_quantity.
      lv_category = get_category( iv_product_id ).
      lv_price = apply_volume_scale( iv_quantity = iv_new_quantity iv_price = ls_line-list_price iv_category = lv_category ).
      lv_rate = determine_discount_rate( is_line = ls_line iv_category = lv_category iv_group = mv_customer_group ).
      IF lv_rate > 50.
        lv_rate = 50.
      ENDIF.
      lv_price = lv_price - lv_price * lv_rate / 100.
      lv_price = apply_customer_discount( iv_amount = lv_price iv_group = mv_customer_group ).
      IF is_holiday_season( ) = abap_true.
        lv_price = apply_seasonal_discount( iv_amount = lv_price iv_category = lv_category ).
      ENDIF.
      IF mv_promo_code IS NOT INITIAL.
        lv_price = apply_promotion( iv_amount = lv_price iv_category = lv_category iv_quantity = iv_new_quantity ).
      ENDIF.
      lv_price = round_price( cap_discount( iv_list = ls_line-list_price iv_net = lv_price ) ).
      cs_result-discount_total = cs_result-discount_total - ls_line-discount.
      ls_line-net_price = lv_price * iv_new_quantity.
      ls_line-discount = ls_line-list_price * iv_new_quantity - ls_line-net_price.
      IF check_minimum_margin( ls_line ) = abap_false AND mv_customer_group <> 'VI'.
        ls_line-net_price = ls_line-list_price * iv_new_quantity * 80 / 100.
        ls_line-discount = ls_line-list_price * iv_new_quantity - ls_line-net_price.
      ENDIF.
      IF check_stock( ls_line ) = abap_false.
        add_message( |Recalculation: { iv_product_id } on backorder| ).
      ENDIF.
      ls_line-status = zcl_mono_demo_order_status=>status-new.
      MODIFY cs_result-lines FROM ls_line INDEX lv_index.
      cs_result-net_total = cs_result-net_total - lv_old_net + ls_line-net_price.
      cs_result-discount_total = cs_result-discount_total + ls_line-discount.
    ENDIF.

    cs_result-freight = calc_freight( is_result = cs_result iv_express = abap_false ).
    cs_result-surcharge = calc_surcharge( cs_result ).
    lv_tmp = cs_result-net_total + cs_result-freight + cs_result-surcharge.
    cs_result-tax = zcl_mono_demo_utils=>calc_tax( iv_amount = lv_tmp iv_country = mv_country ).
    cs_result-gross_total = lv_tmp + cs_result-tax.
    cs_result-messages = mt_messages.
  ENDMETHOD.

  METHOD csv_amount.
    rv_text = |{ iv_amount DECIMALS = 2 }|.
    REPLACE ALL OCCURRENCES OF '.' IN rv_text WITH ','.
  ENDMETHOD.

  METHOD conditions_overlap.
    rv_result = abap_false.
    IF is_first-cond_type <> is_second-cond_type.
      RETURN.
    ENDIF.
    IF is_first-category <> is_second-category.
      RETURN.
    ENDIF.
    IF is_first-customer_group <> is_second-customer_group.
      RETURN.
    ENDIF.
    IF is_first-min_quantity <> is_second-min_quantity.
      RETURN.
    ENDIF.
    IF is_first-valid_to < is_second-valid_from OR is_second-valid_to < is_first-valid_from.
      RETURN.
    ENDIF.
    rv_result = abap_true.
  ENDMETHOD.

  METHOD describe_condition.
    rv_text = |{ is_condition-cond_type }/{ is_condition-category }/{ is_condition-customer_group }/{ is_condition-min_quantity }|.
    IF is_condition-is_percent = abap_true.
      rv_text = |{ rv_text } { is_condition-value }%|.
    ELSE.
      rv_text = |{ rv_text } { is_condition-value }|.
    ENDIF.
  ENDMETHOD.

  METHOD guess_category.
    DATA lv_text TYPE string.

    lv_text = to_upper( iv_description ).
    IF lv_text CS 'LAMP' OR lv_text CS 'SOFA' OR lv_text CS 'RUG' OR lv_text CS 'SHELF'.
      rv_category = 'HOME'.
    ELSEIF lv_text CS 'DESK' OR lv_text CS 'CHAIR' OR lv_text CS 'PAPER' OR lv_text CS 'PRINTER'.
      rv_category = 'OFFICE'.
    ELSEIF lv_text CS 'HOSE' OR lv_text CS 'PLANT' OR lv_text CS 'GRILL' OR lv_text CS 'MOWER'.
      rv_category = 'GARDEN'.
    ELSE.
      rv_category = 'OTHER'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

