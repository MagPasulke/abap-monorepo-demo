CLASS zcx_mono_demo_error DEFINITION PUBLIC INHERITING FROM cx_static_check CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        text     TYPE string OPTIONAL
        previous TYPE REF TO cx_root OPTIONAL.
    METHODS get_text REDEFINITION.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA message TYPE string.
ENDCLASS.

CLASS zcx_mono_demo_error IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    message = text.
  ENDMETHOD.

  METHOD get_text.
    result = message.
  ENDMETHOD.
ENDCLASS.

