CLASS zcl_mono_demo_string_utils DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_constants.
    CLASS-METHODS pad_left
      IMPORTING iv_text        TYPE csequence
                iv_length      TYPE i
                iv_char        TYPE c DEFAULT '0'
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS shorten
      IMPORTING iv_text        TYPE csequence
                iv_length      TYPE i
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS csv_line
      IMPORTING it_values      TYPE string_table
                iv_separator   TYPE c DEFAULT ';'
      RETURNING VALUE(rv_line) TYPE string.
    CLASS-METHODS parse_amount
      IMPORTING iv_text          TYPE csequence
      RETURNING VALUE(rv_amount) TYPE zmono_demo_amount.
    CLASS-METHODS capitalize
      IMPORTING iv_text        TYPE csequence
      RETURNING VALUE(rv_text) TYPE string.
    CLASS-METHODS is_numeric
      IMPORTING iv_text          TYPE csequence
      RETURNING VALUE(rv_result) TYPE abap_bool.
    CLASS-METHODS company_header
      RETURNING VALUE(rt_text) TYPE string_table.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_mono_demo_string_utils IMPLEMENTATION.
  METHOD pad_left.
    DATA lv_missing TYPE i.

    rv_text = iv_text.
    lv_missing = iv_length - strlen( rv_text ).
    IF lv_missing > 0.
      rv_text = repeat( val = iv_char occ = lv_missing ) && rv_text.
    ENDIF.
  ENDMETHOD.

  METHOD shorten.
    rv_text = iv_text.
    IF strlen( rv_text ) > iv_length AND iv_length > 3.
      rv_text = substring( val = rv_text len = iv_length - 3 ) && '...'.
    ENDIF.
  ENDMETHOD.

  METHOD csv_line.
    DATA lv_value TYPE string.

    LOOP AT it_values INTO lv_value.
      IF lv_value CA iv_separator OR lv_value CA '"'.
        REPLACE ALL OCCURRENCES OF '"' IN lv_value WITH '""'.
        lv_value = |"{ lv_value }"|.
      ENDIF.
      IF sy-tabix = 1.
        rv_line = lv_value.
      ELSE.
        rv_line = rv_line && iv_separator && lv_value.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD parse_amount.
    DATA lv_text TYPE string.

    lv_text = iv_text.
    CONDENSE lv_text NO-GAPS.
    IF lv_text CS ','.
      REPLACE ALL OCCURRENCES OF '.' IN lv_text WITH ''.
      REPLACE ',' IN lv_text WITH '.'.
    ENDIF.
    IF is_numeric( lv_text ) = abap_true.
      rv_amount = lv_text.
    ENDIF.
  ENDMETHOD.

  METHOD capitalize.
    DATA lt_words TYPE string_table.
    DATA lv_word TYPE string.

    SPLIT to_lower( iv_text ) AT space INTO TABLE lt_words.
    LOOP AT lt_words INTO lv_word.
      IF lv_word IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_word = to_upper( lv_word(1) ) && substring( val = lv_word off = 1 ).
      IF rv_text IS INITIAL.
        rv_text = lv_word.
      ELSE.
        rv_text = |{ rv_text } { lv_word }|.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD is_numeric.
    rv_result = xsdbool( iv_text CO '0123456789.-' AND iv_text IS NOT INITIAL ).
  ENDMETHOD.

  METHOD company_header.
    APPEND zif_mono_demo_constants~c_company TO rt_text.
    APPEND |{ zcl_mono_demo_utils=>format_date( sy-datum ) } / { sy-uname }| TO rt_text.
  ENDMETHOD.
ENDCLASS.

