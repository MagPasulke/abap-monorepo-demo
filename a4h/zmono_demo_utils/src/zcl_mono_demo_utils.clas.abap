CLASS zcl_mono_demo_utils DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_amount TYPE zmono_demo_amount.
    TYPES ty_string_tab TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    CONSTANTS c_default_warehouse TYPE zmono_demo_warehouse VALUE 'W001'.
    CONSTANTS c_currency TYPE c LENGTH 5 VALUE 'EUR'.
    CONSTANTS c_vat_rate TYPE p LENGTH 5 DECIMALS 2 VALUE '19.00'.
    CONSTANTS c_vat_rate_reduced TYPE p LENGTH 5 DECIMALS 2 VALUE '7.00'.

    CLASS-METHODS format_amount
      IMPORTING iv_amount      TYPE ty_amount
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS format_date
      IMPORTING iv_date        TYPE d
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS add_working_days
      IMPORTING iv_date        TYPE d
                iv_days        TYPE i
      RETURNING VALUE(rv_date) TYPE d.
    CLASS-METHODS is_weekend
      IMPORTING iv_date          TYPE d
      RETURNING VALUE(rv_result) TYPE abap_bool.
    CLASS-METHODS get_customer
      IMPORTING iv_customer_id     TYPE zmono_demo_customer_id
      RETURNING VALUE(rs_customer) TYPE scustom.
    CLASS-METHODS get_customer_name
      IMPORTING iv_customer_id TYPE zmono_demo_customer_id
      RETURNING VALUE(rv_name) TYPE string.
    CLASS-METHODS get_product
      IMPORTING iv_product_id     TYPE zmono_demo_product_id
      RETURNING VALUE(rs_product) TYPE zmono_demo_prod.
    CLASS-METHODS get_list_price
      IMPORTING iv_product_id   TYPE zmono_demo_product_id
      RETURNING VALUE(rv_price) TYPE ty_amount.
    CLASS-METHODS get_net_price
      IMPORTING iv_product_id   TYPE zmono_demo_product_id
                iv_customer_id  TYPE zmono_demo_customer_id
                iv_quantity     TYPE i
      RETURNING VALUE(rv_price) TYPE ty_amount.
    CLASS-METHODS get_available_stock
      IMPORTING iv_product_id      TYPE zmono_demo_product_id
      RETURNING VALUE(rv_quantity) TYPE i.
    CLASS-METHODS reserve_stock
      IMPORTING iv_product_id TYPE zmono_demo_product_id
                iv_quantity   TYPE i
      RETURNING VALUE(rv_ok)  TYPE abap_bool.
    CLASS-METHODS status_text
      IMPORTING iv_status      TYPE zmono_demo_status
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS is_order_open
      IMPORTING iv_status        TYPE zmono_demo_status
      RETURNING VALUE(rv_result) TYPE abap_bool.
    CLASS-METHODS calc_tax
      IMPORTING iv_amount     TYPE ty_amount
                iv_country    TYPE char3 DEFAULT 'DE'
                iv_reduced    TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_tax) TYPE ty_amount.
    CLASS-METHODS gross_amount
      IMPORTING iv_net          TYPE ty_amount
                iv_country      TYPE char3 DEFAULT 'DE'
      RETURNING VALUE(rv_gross) TYPE ty_amount.
    CLASS-METHODS round_amount
      IMPORTING iv_amount        TYPE ty_amount
                iv_step          TYPE ty_amount DEFAULT '0.05'
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    CLASS-METHODS log
      IMPORTING iv_text TYPE csequence.
    CLASS-METHODS get_log
      RETURNING VALUE(rt_messages) TYPE ty_string_tab.
    CLASS-METHODS split_name
      IMPORTING iv_name  TYPE csequence
      EXPORTING ev_first TYPE string
                ev_last  TYPE string.
    CLASS-METHODS is_user_locked
      IMPORTING iv_user          TYPE xubname DEFAULT sy-uname
      RETURNING VALUE(rv_result) TYPE abap_bool.
    CLASS-METHODS get_message_text
      IMPORTING iv_msgid       TYPE symsgid
                iv_msgno       TYPE symsgno
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS conv_alpha_in
      IMPORTING iv_value        TYPE csequence
      RETURNING VALUE(rv_value) TYPE string.
    CLASS-METHODS convert_currency
      IMPORTING iv_amount        TYPE ty_amount
                iv_from          TYPE char5
                iv_to            TYPE char5
      RETURNING VALUE(rv_amount) TYPE ty_amount.
    CLASS-METHODS check_email
      IMPORTING iv_email         TYPE csequence
      RETURNING VALUE(rv_result) TYPE abap_bool.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA go_logger TYPE REF TO zif_mono_demo_logger.
    CLASS-DATA gv_last_error TYPE string.
ENDCLASS.

CLASS zcl_mono_demo_utils IMPLEMENTATION.
  METHOD format_amount.
    rv_text = |{ iv_amount NUMBER = USER DECIMALS = 2 } { c_currency }|.
  ENDMETHOD.

  METHOD format_date.
    rv_text = |{ iv_date DATE = USER }|.
  ENDMETHOD.

  METHOD add_working_days.
    DATA lv_left TYPE i.

    rv_date = iv_date.
    lv_left = iv_days.
    WHILE lv_left > 0.
      rv_date = rv_date + 1.
      IF is_weekend( rv_date ) = abap_false.
        lv_left = lv_left - 1.
      ENDIF.
    ENDWHILE.
  ENDMETHOD.

  METHOD is_weekend.
    DATA lv_base TYPE d VALUE '19000101'.
    DATA lv_weekday TYPE i.

    lv_weekday = ( iv_date - lv_base ) MOD 7.
    rv_result = xsdbool( lv_weekday >= 5 ).
  ENDMETHOD.

  METHOD get_customer.
    DATA lv_id TYPE scustom-id.

    lv_id = iv_customer_id.
    SELECT SINGLE * FROM scustom INTO rs_customer WHERE id = lv_id.
    IF sy-subrc <> 0.
      gv_last_error = |Customer { iv_customer_id } not found|.
    ENDIF.
  ENDMETHOD.

  METHOD get_customer_name.
    DATA ls_customer TYPE scustom.

    ls_customer = get_customer( iv_customer_id ).
    IF ls_customer IS INITIAL.
      rv_name = |Unknown ({ iv_customer_id })|.
    ELSE.
      rv_name = ls_customer-name.
    ENDIF.
  ENDMETHOD.

  METHOD get_product.
    SELECT SINGLE * FROM zmono_demo_prod INTO rs_product WHERE product_id = iv_product_id.
    IF sy-subrc <> 0.
      gv_last_error = |Product { iv_product_id } not found|.
    ENDIF.
  ENDMETHOD.

  METHOD get_list_price.
    rv_price = get_product( iv_product_id )-list_price.
  ENDMETHOD.

  METHOD get_net_price.
    DATA lo_engine TYPE REF TO zcl_mono_demo_pricing_engine.

    CREATE OBJECT lo_engine.
    rv_price = lo_engine->calculate_price( iv_product_id  = iv_product_id
                                           iv_customer_id = iv_customer_id
                                           iv_quantity    = iv_quantity ).
  ENDMETHOD.

  METHOD get_available_stock.
    rv_quantity = zcl_mono_demo_stock_ledger=>get_instance( )->available( iv_product_id ).
  ENDMETHOD.

  METHOD reserve_stock.
    rv_ok = zcl_mono_demo_stock_ledger=>get_instance( )->reserve( iv_product_id = iv_product_id
                                                                  iv_quantity   = iv_quantity ).
  ENDMETHOD.

  METHOD status_text.
    DATA lv_text TYPE dd07t-ddtext.

    SELECT SINGLE ddtext FROM dd07t INTO lv_text
      WHERE domname = 'ZMONO_DEMO_STATUS'
        AND ddlanguage = sy-langu
        AND as4local = 'A'
        AND domvalue_l = iv_status.
    IF sy-subrc = 0.
      rv_text = lv_text.
    ELSE.
      rv_text = iv_status.
    ENDIF.
  ENDMETHOD.

  METHOD is_order_open.
    rv_result = xsdbool( iv_status = zcl_mono_demo_order_status=>status-new
                      OR iv_status = zcl_mono_demo_order_status=>status-confirmed
                      OR iv_status = zcl_mono_demo_order_status=>status-shipped ).
  ENDMETHOD.

  METHOD calc_tax.
    DATA lv_rate TYPE p LENGTH 5 DECIMALS 2.

    CASE iv_country.
      WHEN 'DE'.
        IF iv_reduced = abap_true.
          lv_rate = c_vat_rate_reduced.
        ELSE.
          lv_rate = c_vat_rate.
        ENDIF.
      WHEN 'AT'.
        IF iv_reduced = abap_true.
          lv_rate = 10.
        ELSE.
          lv_rate = 20.
        ENDIF.
      WHEN 'CH'.
        IF iv_reduced = abap_true.
          lv_rate = '2.6'.
        ELSE.
          lv_rate = '8.1'.
        ENDIF.
      WHEN 'FR'.
        IF iv_reduced = abap_true.
          lv_rate = '5.5'.
        ELSE.
          lv_rate = 20.
        ENDIF.
      WHEN OTHERS.
        lv_rate = 0.
    ENDCASE.
    rv_tax = iv_amount * lv_rate / 100.
  ENDMETHOD.

  METHOD gross_amount.
    rv_gross = iv_net + calc_tax( iv_amount = iv_net iv_country = iv_country ).
  ENDMETHOD.

  METHOD round_amount.
    IF iv_step = 0.
      rv_amount = iv_amount.
      RETURN.
    ENDIF.
    rv_amount = round( val = iv_amount / iv_step dec = 0 ) * iv_step.
  ENDMETHOD.

  METHOD log.
    IF go_logger IS NOT BOUND.
      go_logger = NEW zcl_mono_demo_logger( ).
    ENDIF.
    go_logger->info( iv_text ).
  ENDMETHOD.

  METHOD get_log.
    IF go_logger IS BOUND.
      rt_messages = go_logger->messages( ).
    ENDIF.
  ENDMETHOD.

  METHOD split_name.
    DATA lt_parts TYPE ty_string_tab.
    DATA lv_count TYPE i.

    CLEAR: ev_first, ev_last.
    SPLIT condense( iv_name ) AT space INTO TABLE lt_parts.
    lv_count = lines( lt_parts ).
    IF lv_count = 0.
      RETURN.
    ELSEIF lv_count = 1.
      ev_last = lt_parts[ 1 ].
    ELSE.
      ev_last = lt_parts[ lv_count ].
      DELETE lt_parts INDEX lv_count.
      ev_first = concat_lines_of( table = lt_parts sep = ` ` ).
    ENDIF.
  ENDMETHOD.

  METHOD is_user_locked.
    DATA lv_flag TYPE usr02-uflag.

    SELECT SINGLE uflag FROM usr02 INTO lv_flag WHERE bname = iv_user.
    rv_result = xsdbool( sy-subrc = 0 AND lv_flag <> 0 ).
  ENDMETHOD.

  METHOD get_message_text.
    DATA lv_text TYPE t100-text.

    SELECT SINGLE text FROM t100 INTO lv_text
      WHERE sprsl = sy-langu
        AND arbgb = iv_msgid
        AND msgnr = iv_msgno.
    rv_text = lv_text.
  ENDMETHOD.

  METHOD conv_alpha_in.
    DATA lv_value TYPE c LENGTH 10.

    lv_value = iv_value.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = lv_value
      IMPORTING
        output = lv_value.
    rv_value = lv_value.
  ENDMETHOD.

  METHOD convert_currency.
    DATA lv_rate TYPE p LENGTH 8 DECIMALS 5.

    IF iv_from = iv_to.
      rv_amount = iv_amount.
      RETURN.
    ENDIF.
    CASE iv_from.
      WHEN 'USD'.
        lv_rate = '0.92'.
      WHEN 'GBP'.
        lv_rate = '1.17'.
      WHEN 'CHF'.
        lv_rate = '1.04'.
      WHEN OTHERS.
        lv_rate = 1.
    ENDCASE.
    rv_amount = iv_amount * lv_rate.
    IF iv_to <> c_currency.
      gv_last_error = |Conversion to { iv_to } not supported|.
    ENDIF.
  ENDMETHOD.

  METHOD check_email.
    FIND PCRE '^[\w.+-]+@[\w-]+\.[\w.-]+$' IN iv_email.
    rv_result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.
ENDCLASS.

