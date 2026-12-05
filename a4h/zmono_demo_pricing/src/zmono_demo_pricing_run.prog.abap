REPORT zmono_demo_pricing_run.

PARAMETERS: p_cust TYPE zmono_demo_customer_id,
            p_promo TYPE string LOWER CASE,
            p_ctry TYPE char3 DEFAULT 'DE',
            p_qty TYPE i DEFAULT 10,
            p_expr AS CHECKBOX,
            p_debug AS CHECKBOX,
            p_post AS CHECKBOX.

START-OF-SELECTION.
  DATA lt_products TYPE STANDARD TABLE OF zmono_demo_prod.
  DATA lt_lines TYPE zcl_mono_demo_pricing_engine=>ty_lines.
  DATA ls_result TYPE zcl_mono_demo_pricing_engine=>ty_result.
  DATA lo_engine TYPE REF TO zcl_mono_demo_pricing_engine.
  DATA lo_billing TYPE REF TO zcl_mono_demo_billing_run.
  DATA lo_invoice TYPE REF TO zcl_mono_demo_invoice.

  SELECT * FROM zmono_demo_prod INTO TABLE lt_products WHERE active = abap_true.
  LOOP AT lt_products INTO DATA(ls_product).
    APPEND VALUE #( product_id = ls_product-product_id quantity = p_qty ) TO lt_lines.
  ENDLOOP.

  CREATE OBJECT lo_engine EXPORTING iv_country = p_ctry.
  lo_engine->set_debug( p_debug ).
  ls_result = lo_engine->calculate_order( it_lines       = lt_lines
                                          iv_customer_id = p_cust
                                          iv_promo_code  = p_promo
                                          iv_express     = p_expr ).

  WRITE: / 'Customer:', zcl_mono_demo_utils=>get_customer_name( p_cust ).
  ULINE.
  LOOP AT ls_result-lines INTO DATA(ls_line).
    WRITE: / ls_line-product_id, ls_line-quantity, ls_line-list_price, ls_line-discount, ls_line-net_price,
             zcl_mono_demo_utils=>status_text( ls_line-status ).
  ENDLOOP.
  ULINE.
  WRITE: / 'Net:      ', zcl_mono_demo_utils=>format_amount( ls_result-net_total ).
  WRITE: / 'Discount: ', zcl_mono_demo_utils=>format_amount( ls_result-discount_total ).
  WRITE: / 'Freight:  ', zcl_mono_demo_utils=>format_amount( ls_result-freight ).
  WRITE: / 'Surcharge:', zcl_mono_demo_utils=>format_amount( ls_result-surcharge ).
  WRITE: / 'Tax:      ', zcl_mono_demo_utils=>format_amount( ls_result-tax ).
  WRITE: / 'Gross:    ', zcl_mono_demo_utils=>format_amount( ls_result-gross_total ).
  IF ls_result-blocked = abap_true.
    WRITE: / 'Order blocked' COLOR COL_NEGATIVE.
  ENDIF.
  ULINE.
  LOOP AT ls_result-messages INTO DATA(lv_message).
    WRITE: / lv_message.
  ENDLOOP.

  IF p_post = abap_true AND ls_result-blocked = abap_false.
    CREATE OBJECT lo_billing.
    lo_invoice = lo_billing->invoice_pricing( is_result = ls_result iv_customer_id = p_cust ).
    IF lo_invoice IS BOUND.
      LOOP AT NEW zcl_mono_demo_invoice_printer( )->render( lo_invoice ) INTO DATA(lv_text).
        WRITE: / lv_text.
      ENDLOOP.
    ENDIF.
  ENDIF.
