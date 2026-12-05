CLASS zcl_mono_demo_logger DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_logger.
  PRIVATE SECTION.
    DATA messages TYPE zif_mono_demo_logger=>ty_messages.
ENDCLASS.

CLASS zcl_mono_demo_logger IMPLEMENTATION.
  METHOD zif_mono_demo_logger~info.
    APPEND |{ sy-uzeit TIME = ISO } { text }| TO messages.
  ENDMETHOD.

  METHOD zif_mono_demo_logger~messages.
    result = messages.
  ENDMETHOD.
ENDCLASS.
