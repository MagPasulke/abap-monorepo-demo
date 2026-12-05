REPORT zmono_demo_stock_run.

PARAMETERS: p_cat TYPE char10,
            p_days TYPE i DEFAULT 30,
            p_exec AS CHECKBOX.

START-OF-SELECTION.
  DATA(lo_replenishment) = NEW zcl_mono_demo_replenishment( ).
  DATA(lt_proposals) = lo_replenishment->propose( iv_category = p_cat iv_horizon_days = p_days ).

  LOOP AT lt_proposals INTO DATA(ls_proposal).
    WRITE: / ls_proposal-priority,
             ls_proposal-product_id,
             ls_proposal-warehouse,
             ls_proposal-available,
             ls_proposal-demand,
             ls_proposal-proposed,
             zcl_mono_demo_utils=>format_amount( ls_proposal-cost ),
             ls_proposal-reason.
  ENDLOOP.

  IF p_exec = abap_true.
    lo_replenishment->execute( lt_proposals ).
    COMMIT WORK.
    DATA(lv_count) = lines( zcl_mono_demo_stock_ledger=>get_instance( )->movements( ) ).
    WRITE: / lv_count, 'movements posted'.
  ENDIF.
