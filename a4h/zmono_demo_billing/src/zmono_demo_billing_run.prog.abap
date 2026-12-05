REPORT zmono_demo_billing_run.

PARAMETERS: p_date TYPE d DEFAULT sy-datum,
            p_upd AS CHECKBOX.

START-OF-SELECTION.
  DATA lv_name TYPE c LENGTH 30.
  DATA(lo_run) = NEW zcl_mono_demo_billing_run( p_date ).
  DATA(lt_dunnings) = lo_run->run_dunning( p_upd ).

  IF lt_dunnings IS INITIAL.
    WRITE: / 'No overdue invoices'.
    RETURN.
  ENDIF.

  LOOP AT lt_dunnings INTO DATA(ls_dunning).
    lv_name = zcl_mono_demo_utils=>get_customer_name( ls_dunning-customer_id ).
    WRITE: / ls_dunning-invoice_id,
             lv_name,
             ls_dunning-days_overdue,
             ls_dunning-level,
             zcl_mono_demo_utils=>format_amount( ls_dunning-gross ),
             zcl_mono_demo_utils=>format_amount( ls_dunning-fee ),
             ls_dunning-action.
  ENDLOOP.
  ULINE.
  LOOP AT zcl_mono_demo_utils=>get_log( ) INTO DATA(lv_message).
    WRITE: / lv_message.
  ENDLOOP.
