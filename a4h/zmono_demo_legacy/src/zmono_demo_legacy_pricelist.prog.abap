REPORT zmono_demo_legacy_pricelist.

TABLES: zmono_demo_prod.

DATA: BEGIN OF gt_list OCCURS 0,
        product_id  LIKE zmono_demo_prod-product_id,
        description LIKE zmono_demo_prod-description,
        category    LIKE zmono_demo_prod-category,
        list_price  LIKE zmono_demo_prod-list_price,
        net_price   LIKE zmono_demo_prod-list_price,
        stock       TYPE i,
        flag(1)     TYPE c,
      END OF gt_list.
DATA: gt_mail LIKE solisti1 OCCURS 0 WITH HEADER LINE.
DATA: g_text TYPE string.
DATA: g_price(20) TYPE c.
DATA: g_sent TYPE c.
DATA: g_count TYPE i.
DATA: g_low TYPE i.

SELECT-OPTIONS: s_prod FOR zmono_demo_prod-product_id,
                s_cat FOR zmono_demo_prod-category.
PARAMETERS: p_cust TYPE zmono_demo_customer_id,
            p_qty TYPE i DEFAULT 1,
            p_mail AS CHECKBOX,
            p_rcpt(60) TYPE c LOWER CASE.

START-OF-SELECTION.
  SELECT * FROM zmono_demo_prod
    WHERE product_id IN s_prod
      AND category IN s_cat.
    CHECK zmono_demo_prod-active = 'X'.
    CLEAR gt_list.
    MOVE-CORRESPONDING zmono_demo_prod TO gt_list.
    PERFORM lookup USING gt_list-product_id CHANGING gt_list-net_price gt_list-stock.
    IF gt_list-stock < 5.
      gt_list-flag = '!'.
      ADD 1 TO g_low.
    ENDIF.
    APPEND gt_list.
  ENDSELECT.

  SORT gt_list BY category product_id.
  DESCRIBE TABLE gt_list LINES g_count.

  LOOP AT gt_list.
    AT NEW category.
      SKIP.
      WRITE: / gt_list-category COLOR COL_GROUP.
    ENDAT.
    WRITE: / gt_list-flag, gt_list-product_id, gt_list-description,
             gt_list-list_price, gt_list-net_price, gt_list-stock.
  ENDLOOP.
  SKIP.
  WRITE: / g_count, 'products,', g_low, 'with low stock'.

  IF p_mail = 'X'.
    PERFORM mail.
  ENDIF.

FORM lookup USING p_product CHANGING p_net p_stock.
  DATA: l_list LIKE zmono_demo_prod-list_price.
  DATA: l_text TYPE string.

  CALL FUNCTION 'Z_MONO_DEMO_PRICE_LOOKUP'
    EXPORTING
      i_product       = p_product
      i_customer      = p_cust
      i_quantity      = p_qty
    IMPORTING
      e_list_price    = l_list
      e_net_price     = p_net
      e_stock         = p_stock
      e_text          = l_text
    EXCEPTIONS
      unknown_product = 1
      OTHERS          = 2.
  IF sy-subrc NE 0.
    CLEAR: p_net, p_stock.
  ENDIF.
ENDFORM.

FORM mail.
  REFRESH gt_mail.
  LOOP AT gt_list.
    WRITE gt_list-net_price TO g_price.
    CONCATENATE gt_list-product_id gt_list-description g_price INTO gt_mail SEPARATED BY ';'.
    APPEND gt_mail.
  ENDLOOP.
  CALL FUNCTION 'Z_MONO_DEMO_SEND_REPORT'
    EXPORTING
      i_subject   = 'Price list'
      i_recipient = p_rcpt
    IMPORTING
      e_sent      = g_sent
    TABLES
      t_lines     = gt_mail
    EXCEPTIONS
      cancelled   = 1
      send_error  = 2
      OTHERS      = 3.
  IF sy-subrc = 0 AND g_sent = 'X'.
    MESSAGE s001(00) WITH 'Price list sent'.
  ELSE.
    MESSAGE s001(00) WITH 'Price list not sent' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.
