INTERFACE zif_mono_demo_logger PUBLIC.
  TYPES ty_messages TYPE STANDARD TABLE OF string WITH EMPTY KEY.
  METHODS info
    IMPORTING
      text TYPE csequence.
  METHODS messages
    RETURNING
      VALUE(result) TYPE ty_messages.
ENDINTERFACE.
