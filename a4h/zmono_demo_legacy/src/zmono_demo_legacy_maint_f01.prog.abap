FORM read_products.
  REFRESH gt_prod.
  SELECT * FROM zmono_demo_prod
    WHERE product_id IN s_prod
      AND category IN s_cat.
    CLEAR gt_prod.
    MOVE-CORRESPONDING zmono_demo_prod TO gt_prod.
    SELECT * FROM zmono_demo_stck INTO gt_stock
      WHERE product_id = zmono_demo_prod-product_id.
      ADD gt_stock-quantity TO gt_prod-stock.
      ADD gt_stock-reserved TO gt_prod-reserved.
    ENDSELECT.
    APPEND gt_prod.
  ENDSELECT.
ENDFORM.

FORM list_products.
  DATA: l_color TYPE i.

  SORT gt_prod BY category product_id.
  LOOP AT gt_prod.
    AT NEW category.
      SKIP.
      FORMAT COLOR COL_GROUP.
      WRITE: / gt_prod-category.
      FORMAT COLOR OFF.
    ENDAT.
    IF gt_prod-active NE 'X'.
      l_color = 6.
    ELSEIF gt_prod-stock - gt_prod-reserved <= 0.
      l_color = 7.
    ELSE.
      l_color = 0.
    ENDIF.
    FORMAT COLOR = l_color.
    WRITE gt_prod-list_price TO g_price.
    WRITE: / gt_prod-product_id, gt_prod-description, g_price, gt_prod-stock, gt_prod-reserved, gt_prod-active.
    FORMAT COLOR OFF.
  ENDLOOP.
ENDFORM.

FORM upload_file.
  DATA: l_filename TYPE string.

  REFRESH gt_upload.
  l_filename = p_file.
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = l_filename
      filetype                = 'ASC'
    TABLES
      data_tab                = gt_upload
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      OTHERS                  = 17.
  IF sy-subrc NE 0.
    MESSAGE e001(zmono_demo) WITH 'Upload failed' p_file.
  ENDIF.
ENDFORM.

FORM parse_upload.
  DATA: l_id(10) TYPE c,
        l_desc(40) TYPE c,
        l_cat(10) TYPE c,
        l_price(20) TYPE c,
        l_active(1) TYPE c.

  REFRESH gt_prod.
  LOOP AT gt_upload.
    IF sy-tabix = 1.
      CONTINUE.
    ENDIF.
    CLEAR: l_id, l_desc, l_cat, l_price, l_active.
    SPLIT gt_upload AT ';' INTO l_id l_desc l_cat l_price l_active.
    CLEAR gt_prod.
    TRANSLATE l_id TO UPPER CASE.
    TRANSLATE l_cat TO UPPER CASE.
    CONDENSE l_price NO-GAPS.
    REPLACE ',' WITH '.' INTO l_price.
    MOVE l_id TO gt_prod-product_id.
    MOVE l_desc TO gt_prod-description.
    MOVE l_cat TO gt_prod-category.
    IF l_price CO '0123456789. '.
      MOVE l_price TO gt_prod-list_price.
    ELSE.
      gt_prod-msg = 'Invalid price'.
      ADD 1 TO g_errors.
    ENDIF.
    IF l_active = 'X' OR l_active = '1' OR l_active = 'Y'.
      gt_prod-active = 'X'.
    ENDIF.
    SELECT SINGLE * FROM zmono_demo_prod WHERE product_id = gt_prod-product_id.
    IF sy-subrc = 0.
      gt_prod-action = c_update.
    ELSE.
      gt_prod-action = c_insert.
    ENDIF.
    IF gt_prod-product_id IS INITIAL.
      gt_prod-msg = 'Product number missing'.
      ADD 1 TO g_errors.
    ENDIF.
    APPEND gt_prod.
  ENDLOOP.
ENDFORM.

FORM post_upload.
  LOOP AT gt_prod WHERE msg IS INITIAL.
    g_tabix = sy-tabix.
    MOVE-CORRESPONDING gt_prod TO zmono_demo_prod.
    IF p_test = 'X'.
      gt_prod-msg = 'Test run'.
      MODIFY gt_prod INDEX g_tabix.
      CONTINUE.
    ENDIF.
    CASE gt_prod-action.
      WHEN c_insert.
        INSERT zmono_demo_prod.
        IF sy-subrc = 0.
          ADD 1 TO g_inserted.
          gt_prod-msg = 'Created'.
        ELSE.
          ADD 1 TO g_errors.
          gt_prod-msg = 'Insert failed'.
        ENDIF.
      WHEN c_update.
        UPDATE zmono_demo_prod.
        IF sy-subrc = 0.
          ADD 1 TO g_updated.
          gt_prod-msg = 'Changed'.
        ELSE.
          ADD 1 TO g_errors.
          gt_prod-msg = 'Update failed'.
        ENDIF.
    ENDCASE.
    MODIFY gt_prod INDEX g_tabix.
  ENDLOOP.
  IF p_test NE 'X'.
    COMMIT WORK.
  ENDIF.
ENDFORM.

FORM deactivate_products.
  CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
    EXPORTING
      textline1 = 'Deactivate products without stock?'
      titel     = 'Deactivate'
    IMPORTING
      answer    = g_answer.
  IF g_answer NE 'J' AND g_answer NE 'Y'.
    EXIT.
  ENDIF.
  LOOP AT gt_prod WHERE active = 'X'.
    IF gt_prod-stock = 0 AND gt_prod-reserved = 0.
      IF p_test NE 'X'.
        UPDATE zmono_demo_prod SET active = space WHERE product_id = gt_prod-product_id.
        DELETE FROM zmono_demo_stck WHERE product_id = gt_prod-product_id.
      ENDIF.
      ADD 1 TO g_deleted.
      gt_prod-action = c_delete.
      gt_prod-msg = 'Deactivated'.
      MODIFY gt_prod.
    ENDIF.
  ENDLOOP.
  IF p_test NE 'X'.
    COMMIT WORK.
  ENDIF.
ENDFORM.

FORM protocol.
  SKIP.
  ULINE.
  LOOP AT gt_prod WHERE msg IS NOT INITIAL.
    WRITE: / gt_prod-product_id, gt_prod-action, gt_prod-msg.
  ENDLOOP.
  ULINE.
  WRITE: / 'Created:', g_inserted, 'Changed:', g_updated, 'Deactivated:', g_deleted, 'Errors:', g_errors.
  IF p_test = 'X'.
    WRITE: / 'Test run, no changes saved' COLOR COL_NEGATIVE.
  ENDIF.
ENDFORM.
