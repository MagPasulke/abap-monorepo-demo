CLASS zcl_mono_demo_text_utils DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS reverse_text
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    CLASS-METHODS is_palindrome
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    CLASS-METHODS count_words
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_mono_demo_text_utils IMPLEMENTATION.
  METHOD reverse_text.
    result = reverse( text ).
  ENDMETHOD.

  METHOD is_palindrome.
    DATA(normalized) = to_lower( replace( val = text pcre = `[^a-zA-Z0-9]` with = `` occ = 0 ) ).
    result = xsdbool( normalized = reverse( normalized ) ).
  ENDMETHOD.

  METHOD count_words.
    DATA(trimmed) = condense( text ).
    IF trimmed IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT trimmed AT space INTO TABLE DATA(words).
    result = lines( words ).
  ENDMETHOD.
ENDCLASS.
