REPORT zmono_demo_legacy_invoices LINE-SIZE 160.

TABLES: zmono_demo_invh, usr02.

DATA: BEGIN OF gt_journal OCCURS 0,
        invoice_id   LIKE zmono_demo_invh-invoice_id,
        customer_id  LIKE zmono_demo_invh-customer_id,
        name(30)     TYPE c,
        status       LIKE zmono_demo_invh-status,
        net          LIKE zmono_demo_invh-net_amount,
        tax          LIKE zmono_demo_invh-tax_amount,
        gross        LIKE zmono_demo_invh-gross_amount,
        created_on   LIKE zmono_demo_invh-created_on,
        created_by   LIKE zmono_demo_invh-created_by,
        user_type    LIKE usr02-ustyp,
        level        LIKE zmono_demo_invh-dunning_level,
        age          TYPE i,
      END OF gt_journal.

DATA: BEGIN OF gt_cust OCCURS 0,
        customer_id LIKE zmono_demo_invh-customer_id,
        count       TYPE i,
        gross       LIKE zmono_demo_invh-gross_amount,
      END OF gt_cust.

DATA: g_sum_net LIKE zmono_demo_invh-net_amount.
DATA: g_sum_tax LIKE zmono_demo_invh-tax_amount.
DATA: g_sum_gross LIKE zmono_demo_invh-gross_amount.
DATA: g_count TYPE i.
DATA: g_avg LIKE zmono_demo_invh-gross_amount.
DATA: g_pct TYPE p DECIMALS 2.
DATA: g_text(100) TYPE c.
DATA: g_msg TYPE string.
DATA: g_old_status LIKE zmono_demo_invh-status.

SELECT-OPTIONS: s_inv FOR zmono_demo_invh-invoice_id,
                s_cust FOR zmono_demo_invh-customer_id,
                s_date FOR zmono_demo_invh-created_on,
                s_stat FOR zmono_demo_invh-status.
PARAMETERS: p_top TYPE i DEFAULT 10,
            p_users AS CHECKBOX DEFAULT 'X'.

START-OF-SELECTION.
  PERFORM select_invoices.
  PERFORM enrich.
  PERFORM totals.

END-OF-SELECTION.
  PERFORM print_journal.
  PERFORM print_top_customers.

FORM select_invoices.
  REFRESH gt_journal.
  SELECT * FROM zmono_demo_invh
    WHERE invoice_id IN s_inv
      AND customer_id IN s_cust
      AND created_on IN s_date
      AND status IN s_stat.
    CLEAR gt_journal.
    MOVE zmono_demo_invh-invoice_id TO gt_journal-invoice_id.
    MOVE zmono_demo_invh-customer_id TO gt_journal-customer_id.
    MOVE zmono_demo_invh-status TO gt_journal-status.
    MOVE zmono_demo_invh-net_amount TO gt_journal-net.
    MOVE zmono_demo_invh-tax_amount TO gt_journal-tax.
    MOVE zmono_demo_invh-gross_amount TO gt_journal-gross.
    MOVE zmono_demo_invh-created_on TO gt_journal-created_on.
    MOVE zmono_demo_invh-created_by TO gt_journal-created_by.
    MOVE zmono_demo_invh-dunning_level TO gt_journal-level.
    APPEND gt_journal.
  ENDSELECT.
  IF sy-subrc NE 0.
    MESSAGE s001(zmono_demo) WITH 'No invoices selected'.
  ENDIF.
ENDFORM.

FORM enrich.
  LOOP AT gt_journal.
    gt_journal-name = zcl_mono_demo_utils=>get_customer_name( gt_journal-customer_id ).
    COMPUTE gt_journal-age = sy-datum - gt_journal-created_on.
    IF p_users = 'X'.
      SELECT SINGLE * FROM usr02 WHERE bname = gt_journal-created_by.
      IF sy-subrc = 0.
        MOVE usr02-ustyp TO gt_journal-user_type.
      ENDIF.
    ENDIF.
    MODIFY gt_journal.

    READ TABLE gt_cust WITH KEY customer_id = gt_journal-customer_id.
    IF sy-subrc = 0.
      ADD 1 TO gt_cust-count.
      ADD gt_journal-gross TO gt_cust-gross.
      MODIFY gt_cust INDEX sy-tabix.
    ELSE.
      CLEAR gt_cust.
      gt_cust-customer_id = gt_journal-customer_id.
      gt_cust-count = 1.
      gt_cust-gross = gt_journal-gross.
      APPEND gt_cust.
    ENDIF.
  ENDLOOP.
ENDFORM.

FORM totals.
  CLEAR: g_sum_net, g_sum_tax, g_sum_gross, g_count.
  LOOP AT gt_journal WHERE status NE 'CL'.
    ADD gt_journal-net TO g_sum_net.
    ADD gt_journal-tax TO g_sum_tax.
    ADD gt_journal-gross TO g_sum_gross.
    ADD 1 TO g_count.
  ENDLOOP.
  IF g_count > 0.
    g_avg = g_sum_gross.
    DIVIDE g_avg BY g_count.
  ENDIF.
ENDFORM.

FORM print_journal.
  SORT gt_journal BY status created_on invoice_id.
  CLEAR g_old_status.
  LOOP AT gt_journal.
    ON CHANGE OF gt_journal-status.
      SKIP.
      g_msg = zcl_mono_demo_utils=>status_text( gt_journal-status ).
      WRITE: / g_msg COLOR COL_GROUP.
      ULINE.
    ENDON.
    WRITE: / gt_journal-invoice_id, gt_journal-customer_id, gt_journal-name,
             gt_journal-created_on, gt_journal-net, gt_journal-tax, gt_journal-gross.
    IF gt_journal-level > 0.
      WRITE: 'M', gt_journal-level.
    ENDIF.
    IF gt_journal-age > 90 AND gt_journal-status = 'IN'.
      WRITE: '!!' COLOR COL_NEGATIVE.
    ENDIF.
    IF gt_journal-user_type NE 'A' AND gt_journal-user_type IS NOT INITIAL.
      WRITE: gt_journal-created_by COLOR COL_TOTAL.
    ENDIF.
  ENDLOOP.
  SKIP.
  ULINE.
  WRITE: / 'Invoices:', g_count, 'Net:', g_sum_net, 'Tax:', g_sum_tax, 'Gross:', g_sum_gross.
  WRITE: / 'Average:', g_avg.
ENDFORM.

FORM print_top_customers.
  DATA: l_rank TYPE i.
  DATA: l_name TYPE string.

  SORT gt_cust BY gross DESCENDING.
  SKIP 2.
  WRITE: / 'Top customers'.
  ULINE.
  LOOP AT gt_cust.
    ADD 1 TO l_rank.
    IF l_rank > p_top.
      EXIT.
    ENDIF.
    IF g_sum_gross <> 0.
      g_pct = gt_cust-gross * 100.
      DIVIDE g_pct BY g_sum_gross.
    ENDIF.
    l_name = zcl_mono_demo_utils=>get_customer_name( gt_cust-customer_id ).
    CONCATENATE gt_cust-customer_id l_name INTO g_text SEPARATED BY space.
    WRITE: / l_rank, g_text(50), gt_cust-count, gt_cust-gross, g_pct, '%'.
  ENDLOOP.
ENDFORM.
