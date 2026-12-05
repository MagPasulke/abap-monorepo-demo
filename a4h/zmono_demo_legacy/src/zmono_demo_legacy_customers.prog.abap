REPORT zmono_demo_legacy_customers NO STANDARD PAGE HEADING LINE-SIZE 200.

TYPE-POOLS: slis.
TABLES: scustom, sbook.

DATA: BEGIN OF gt_out OCCURS 0,
        id        LIKE scustom-id,
        name      LIKE scustom-name,
        city      LIKE scustom-city,
        country   LIKE scustom-country,
        custtype  LIKE scustom-custtype,
        discount  LIKE scustom-discount,
        bookings  TYPE i,
        revenue   LIKE sbook-loccuram,
        cancelled TYPE i,
        segment(10) TYPE c,
        email     LIKE scustom-email,
      END OF gt_out.

DATA: gt_book LIKE sbook OCCURS 0 WITH HEADER LINE.
DATA: gt_fieldcat TYPE slis_t_fieldcat_alv.
DATA: gs_fieldcat TYPE slis_fieldcat_alv.
DATA: g_count TYPE i.
DATA: g_total LIKE sbook-loccuram.
DATA: g_text(80) TYPE c.
DATA: g_answer TYPE c.
DATA: g_tabix LIKE sy-tabix.
DATA: g_old_country LIKE scustom-country.
DATA: g_unused TYPE string.

SELECT-OPTIONS: s_id FOR scustom-id,
                s_city FOR scustom-city,
                s_ctry FOR scustom-country.
PARAMETERS: p_type LIKE scustom-custtype DEFAULT space,
            p_book AS CHECKBOX DEFAULT 'X',
            p_alv AS CHECKBOX DEFAULT 'X',
            p_file LIKE rlgrap-filename DEFAULT 'C:\temp\customers.txt',
            p_down AS CHECKBOX DEFAULT space.

INITIALIZATION.
  MOVE 'DE' TO s_ctry-low.
  MOVE 'I' TO s_ctry-sign.
  MOVE 'EQ' TO s_ctry-option.
  APPEND s_ctry.

AT SELECTION-SCREEN.
  IF p_down EQ 'X' AND p_file IS INITIAL.
    MESSAGE e001(00) WITH 'File name missing'.
  ENDIF.

START-OF-SELECTION.
  PERFORM read_customers.
  IF p_book EQ 'X'.
    PERFORM read_bookings.
  ENDIF.
  PERFORM classify TABLES gt_out.
  PERFORM sort_output.

END-OF-SELECTION.
  DESCRIBE TABLE gt_out LINES g_count.
  IF g_count EQ 0.
    WRITE: / 'No customers selected'.
    EXIT.
  ENDIF.
  IF p_alv EQ 'X'.
    PERFORM build_fieldcat.
    PERFORM display_alv.
  ELSE.
    PERFORM write_list.
  ENDIF.
  IF p_down EQ 'X'.
    PERFORM download USING p_file.
  ENDIF.

FORM read_customers.
  REFRESH gt_out.
  SELECT * FROM scustom
    WHERE id IN s_id
      AND city IN s_city
      AND country IN s_ctry.
    IF p_type NE space AND scustom-custtype NE p_type.
      CONTINUE.
    ENDIF.
    CLEAR gt_out.
    MOVE scustom-id TO gt_out-id.
    MOVE scustom-name TO gt_out-name.
    MOVE scustom-city TO gt_out-city.
    MOVE scustom-country TO gt_out-country.
    MOVE scustom-custtype TO gt_out-custtype.
    MOVE scustom-discount TO gt_out-discount.
    MOVE scustom-email TO gt_out-email.
    TRANSLATE gt_out-name TO UPPER CASE.
    APPEND gt_out.
  ENDSELECT.
ENDFORM.

FORM read_bookings.
  DATA: l_count TYPE i.
  DATA: l_customer LIKE scustom.

  LOOP AT gt_out.
    g_tabix = sy-tabix.
    REFRESH gt_book.
    CALL FUNCTION 'Z_MONO_DEMO_GET_CUSTOMER'
      EXPORTING
        i_id             = gt_out-id
        i_with_cancelled = 'X'
      IMPORTING
        e_customer       = l_customer
        e_count          = l_count
      TABLES
        t_bookings       = gt_book
      EXCEPTIONS
        not_found        = 1
        no_bookings      = 2
        OTHERS           = 3.
    IF sy-subrc NE 0.
      CONTINUE.
    ENDIF.
    LOOP AT gt_book.
      IF gt_book-cancelled EQ 'X'.
        ADD 1 TO gt_out-cancelled.
      ELSE.
        ADD 1 TO gt_out-bookings.
        ADD gt_book-loccuram TO gt_out-revenue.
      ENDIF.
    ENDLOOP.
    MODIFY gt_out INDEX g_tabix.
  ENDLOOP.
ENDFORM.

FORM classify TABLES pt_out STRUCTURE gt_out.
  LOOP AT pt_out.
    IF pt_out-custtype EQ 'B'.
      IF pt_out-revenue > 50000.
        pt_out-segment = 'KEY'.
      ELSEIF pt_out-revenue > 10000.
        pt_out-segment = 'BUSINESS'.
      ELSE.
        pt_out-segment = 'SMALL'.
      ENDIF.
    ELSE.
      IF pt_out-bookings > 10.
        IF pt_out-cancelled > pt_out-bookings / 2.
          pt_out-segment = 'RISK'.
        ELSE.
          pt_out-segment = 'FREQUENT'.
        ENDIF.
      ELSEIF pt_out-bookings > 0.
        pt_out-segment = 'PRIVATE'.
      ELSE.
        pt_out-segment = 'INACTIVE'.
      ENDIF.
    ENDIF.
    IF pt_out-discount > 20 AND pt_out-segment NE 'KEY'.
      CONCATENATE pt_out-segment '*' INTO pt_out-segment.
    ENDIF.
    MODIFY pt_out.
  ENDLOOP.
ENDFORM.

FORM sort_output.
  SORT gt_out BY country ASCENDING revenue DESCENDING.
ENDFORM.

FORM write_list.
  CLEAR g_old_country.
  LOOP AT gt_out.
    IF gt_out-country NE g_old_country.
      IF g_old_country IS NOT INITIAL.
        ULINE.
        WRITE: / 'Total', g_old_country, g_total.
        SKIP.
      ENDIF.
      CLEAR g_total.
      g_old_country = gt_out-country.
      FORMAT COLOR COL_HEADING.
      WRITE: / 'Country:', gt_out-country.
      FORMAT COLOR OFF.
    ENDIF.
    WRITE: / gt_out-id, gt_out-name(25), gt_out-city(20), gt_out-segment,
             gt_out-bookings, gt_out-cancelled, gt_out-revenue.
    ADD gt_out-revenue TO g_total.
  ENDLOOP.
  ULINE.
  WRITE: / 'Total', g_old_country, g_total..
ENDFORM.

FORM build_fieldcat.
  REFRESH gt_fieldcat.
  PERFORM add_field USING 'ID'        'Customer'  10.
  PERFORM add_field USING 'NAME'      'Name'      25.
  PERFORM add_field USING 'CITY'      'City'      20.
  PERFORM add_field USING 'COUNTRY'   'Country'    3.
  PERFORM add_field USING 'SEGMENT'   'Segment'   10.
  PERFORM add_field USING 'BOOKINGS'  'Bookings'   8.
  PERFORM add_field USING 'CANCELLED' 'Cancelled'  8.
  PERFORM add_field USING 'REVENUE'   'Revenue'   15.
  PERFORM add_field USING 'EMAIL'     'E-Mail'    30.
ENDFORM.

FORM add_field USING p_name p_text p_len.
  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = p_name.
  gs_fieldcat-seltext_m = p_text.
  gs_fieldcat-outputlen = p_len.
  gs_fieldcat-tabname = 'GT_OUT'.
  APPEND gs_fieldcat TO gt_fieldcat.
ENDFORM.

FORM display_alv.
  CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      it_fieldcat        = gt_fieldcat
    TABLES
      t_outtab           = gt_out
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.
  IF sy-subrc <> 0.
    WRITE: / 'ALV error', sy-subrc.
  ENDIF.
ENDFORM.

FORM download USING p_filename.
  CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
    EXPORTING
      textline1 = 'Download customer list?'
      titel     = 'Download'
    IMPORTING
      answer    = g_answer.
  CHECK g_answer EQ 'J' OR g_answer EQ 'Y'.
  CALL FUNCTION 'WS_DOWNLOAD'
    EXPORTING
      filename                = p_filename
      filetype                = 'ASC'
    TABLES
      data_tab                = gt_out
    EXCEPTIONS
      file_open_error         = 1
      file_write_error        = 2
      invalid_filesize        = 3
      invalid_type            = 4
      no_batch                = 5
      unknown_error           = 6
      invalid_table_width     = 7
      gui_refuse_filetransfer = 8
      customer_error          = 9
      OTHERS                  = 10.
  IF sy-subrc NE 0.
    CONCATENATE 'Download failed:' p_filename INTO g_text SEPARATED BY space.
    WRITE: / g_text.
  ENDIF.
ENDFORM.
