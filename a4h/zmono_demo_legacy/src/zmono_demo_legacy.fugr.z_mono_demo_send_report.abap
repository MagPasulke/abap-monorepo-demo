FUNCTION z_mono_demo_send_report.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_SUBJECT) TYPE  C
*"     VALUE(I_RECIPIENT) TYPE  C
*"     VALUE(I_CONFIRM) TYPE  C DEFAULT 'X'
*"  EXPORTING
*"     VALUE(E_SENT) TYPE  C
*"  TABLES
*"      T_LINES STRUCTURE  SOLISTI1
*"  EXCEPTIONS
*"      CANCELLED
*"      SEND_ERROR
*"----------------------------------------------------------------------
  DATA: ls_doc LIKE sodocchgi1.
  DATA: lt_receivers LIKE somlreci1 OCCURS 0 WITH HEADER LINE.
  DATA: l_answer TYPE c.
  DATA: l_lines TYPE i.

  e_sent = space.

  IF i_confirm EQ 'X' AND sy-batch EQ space.
    CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
      EXPORTING
        textline1 = 'Send report now?'
        textline2 = i_recipient
        titel     = i_subject
      IMPORTING
        answer    = l_answer.
    IF l_answer NE 'J' AND l_answer NE 'Y'.
      RAISE cancelled.
    ENDIF.
  ENDIF.

  DESCRIBE TABLE t_lines LINES l_lines.
  MOVE i_subject TO ls_doc-obj_descr.
  MOVE 'ZMONO' TO ls_doc-obj_name.
  ls_doc-doc_size = l_lines * 255.

  CLEAR lt_receivers.
  MOVE i_recipient TO lt_receivers-receiver.
  MOVE 'U' TO lt_receivers-rec_type.
  APPEND lt_receivers.

  CALL FUNCTION 'SO_NEW_DOCUMENT_SEND_API1'
    EXPORTING
      document_data              = ls_doc
      document_type              = 'RAW'
      commit_work                = 'X'
    TABLES
      object_content             = t_lines
      receivers                  = lt_receivers
    EXCEPTIONS
      too_many_receivers         = 1
      document_not_sent          = 2
      document_type_not_exist    = 3
      operation_no_authorization = 4
      parameter_error            = 5
      x_error                    = 6
      enqueue_error              = 7
      OTHERS                     = 8.
  IF sy-subrc NE 0.
    RAISE send_error.
  ENDIF.
  e_sent = 'X'.

ENDFUNCTION.
