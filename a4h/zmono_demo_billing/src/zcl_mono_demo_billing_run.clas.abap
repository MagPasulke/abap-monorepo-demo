CLASS zcl_mono_demo_billing_run DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_invoices TYPE STANDARD TABLE OF REF TO zcl_mono_demo_invoice WITH DEFAULT KEY.
    TYPES ty_orders TYPE STANDARD TABLE OF REF TO zcl_mono_demo_order WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_dunning,
        invoice_id   TYPE char10,
        customer_id  TYPE zmono_demo_customer_id,
        days_overdue TYPE i,
        level        TYPE i,
        fee          TYPE zmono_demo_amount,
        gross        TYPE zmono_demo_amount,
        action       TYPE string,
      END OF ty_dunning,
      ty_dunnings TYPE STANDARD TABLE OF ty_dunning WITH DEFAULT KEY.

    METHODS constructor
      IMPORTING iv_key_date TYPE d DEFAULT sy-datum.
    METHODS invoice_orders
      IMPORTING it_orders          TYPE ty_orders
                iv_customer_id     TYPE zmono_demo_customer_id
      RETURNING VALUE(rt_invoices) TYPE ty_invoices.
    METHODS invoice_pricing
      IMPORTING is_result         TYPE zcl_mono_demo_pricing_engine=>ty_result
                iv_customer_id    TYPE zmono_demo_customer_id
      RETURNING VALUE(ro_invoice) TYPE REF TO zcl_mono_demo_invoice.
    METHODS run_dunning
      IMPORTING iv_update          TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rt_dunnings) TYPE ty_dunnings.
    METHODS get_invoices
      RETURNING VALUE(rt_invoices) TYPE ty_invoices.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA mv_key_date TYPE d.
    DATA mt_invoices TYPE ty_invoices.
    DATA mt_errors TYPE string_table.

    METHODS calc_fee
      IMPORTING iv_level      TYPE i
                iv_gross      TYPE zmono_demo_amount
                iv_business   TYPE abap_bool
      RETURNING VALUE(rv_fee) TYPE zmono_demo_amount.
    METHODS is_business_customer
      IMPORTING iv_customer_id   TYPE zmono_demo_customer_id
      RETURNING VALUE(rv_result) TYPE abap_bool.
ENDCLASS.

CLASS zcl_mono_demo_billing_run IMPLEMENTATION.
  METHOD constructor.
    mv_key_date = iv_key_date.
  ENDMETHOD.

  METHOD invoice_orders.
    DATA lo_order TYPE REF TO zcl_mono_demo_order.
    DATA lo_invoice TYPE REF TO zcl_mono_demo_invoice.

    LOOP AT it_orders INTO lo_order.
      IF lo_order->status( ) <> zcl_mono_demo_order_status=>status-shipped.
        APPEND |Order not shipped, status { zcl_mono_demo_utils=>status_text( lo_order->status( ) ) }| TO mt_errors.
        CONTINUE.
      ENDIF.
      lo_invoice = zcl_mono_demo_invoice=>create_from_order( io_order = lo_order iv_customer_id = iv_customer_id ).
      IF lo_invoice->post( ) = abap_true.
        APPEND lo_invoice TO rt_invoices.
        APPEND lo_invoice TO mt_invoices.
      ELSE.
        APPEND |Invoice { lo_invoice->invoice_id( ) } could not be posted| TO mt_errors.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD invoice_pricing.
    IF is_result-blocked = abap_true.
      RETURN.
    ENDIF.
    ro_invoice = zcl_mono_demo_invoice=>create_from_pricing( is_result = is_result iv_customer_id = iv_customer_id ).
    IF ro_invoice->post( ) = abap_true.
      APPEND ro_invoice TO mt_invoices.
    ENDIF.
  ENDMETHOD.

  METHOD get_invoices.
    rt_invoices = mt_invoices.
  ENDMETHOD.

  METHOD run_dunning.
    DATA lt_open TYPE STANDARD TABLE OF zmono_demo_invh.
    DATA ls_open TYPE zmono_demo_invh.
    DATA ls_dunning TYPE ty_dunning.
    DATA lv_due_date TYPE d.
    DATA lv_business TYPE abap_bool.
    DATA lv_customer TYPE zmono_demo_customer_id.
    DATA lv_customer_total TYPE zmono_demo_amount.
    DATA lv_count TYPE i.

    SELECT * FROM zmono_demo_invh INTO TABLE lt_open
      WHERE status = zcl_mono_demo_order_status=>status-invoiced.
    SORT lt_open BY customer_id created_on.

    LOOP AT lt_open INTO ls_open.
      CLEAR ls_dunning.
      IF ls_open-customer_id <> lv_customer.
        lv_customer = ls_open-customer_id.
        lv_customer_total = 0.
        lv_business = is_business_customer( ls_open-customer_id ).
      ENDIF.
      lv_customer_total = lv_customer_total + ls_open-gross_amount.

      IF lv_business = abap_true.
        lv_due_date = zcl_mono_demo_utils=>add_working_days( iv_date = ls_open-created_on iv_days = 30 ).
      ELSE.
        lv_due_date = zcl_mono_demo_utils=>add_working_days( iv_date = ls_open-created_on iv_days = 14 ).
      ENDIF.
      IF mv_key_date <= lv_due_date.
        CONTINUE.
      ENDIF.

      ls_dunning-invoice_id = ls_open-invoice_id.
      ls_dunning-customer_id = ls_open-customer_id.
      ls_dunning-gross = ls_open-gross_amount.
      ls_dunning-days_overdue = mv_key_date - lv_due_date.

      IF ls_dunning-days_overdue > 60.
        IF ls_open-dunning_level >= 3.
          ls_dunning-level = 4.
          ls_dunning-action = 'Collection agency'.
        ELSE.
          ls_dunning-level = 3.
          ls_dunning-action = 'Final notice'.
        ENDIF.
      ELSEIF ls_dunning-days_overdue > 30.
        IF ls_open-dunning_level >= 2.
          ls_dunning-level = 3.
          ls_dunning-action = 'Final notice'.
        ELSE.
          ls_dunning-level = 2.
          ls_dunning-action = 'Second reminder'.
        ENDIF.
      ELSEIF ls_dunning-days_overdue > 7.
        IF ls_open-gross_amount < 5 AND lv_business = abap_false.
          ls_dunning-action = 'Below threshold'.
          CONTINUE.
        ENDIF.
        ls_dunning-level = 1.
        ls_dunning-action = 'Reminder'.
      ELSE.
        CONTINUE.
      ENDIF.

      IF lv_customer_total > 5000 AND ls_dunning-level < 3.
        ls_dunning-level = ls_dunning-level + 1.
        ls_dunning-action = |{ ls_dunning-action } (high exposure)|.
      ENDIF.

      ls_dunning-fee = calc_fee( iv_level = ls_dunning-level iv_gross = ls_open-gross_amount iv_business = lv_business ).
      APPEND ls_dunning TO rt_dunnings.
      lv_count = lv_count + 1.

      IF iv_update = abap_true AND ls_dunning-level > ls_open-dunning_level.
        UPDATE zmono_demo_invh SET dunning_level = ls_dunning-level
          WHERE invoice_id = ls_open-invoice_id.
      ENDIF.
    ENDLOOP.

    zcl_mono_demo_utils=>log( |Dunning run { zcl_mono_demo_utils=>format_date( mv_key_date ) }: { lv_count } notices| ).
  ENDMETHOD.

  METHOD calc_fee.
    CASE iv_level.
      WHEN 1.
        rv_fee = 0.
      WHEN 2.
        rv_fee = 5.
      WHEN 3.
        rv_fee = 10.
        IF iv_gross > 1000.
          rv_fee = iv_gross / 100.
        ENDIF.
      WHEN OTHERS.
        rv_fee = 40.
    ENDCASE.
    IF iv_business = abap_true AND iv_level >= 2.
      rv_fee = rv_fee + 40.
    ENDIF.
  ENDMETHOD.

  METHOD is_business_customer.
    DATA ls_customer TYPE scustom.

    ls_customer = zcl_mono_demo_utils=>get_customer( iv_customer_id ).
    rv_result = xsdbool( ls_customer-custtype = 'B' ).
  ENDMETHOD.
ENDCLASS.

