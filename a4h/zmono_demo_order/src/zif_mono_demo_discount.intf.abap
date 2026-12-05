INTERFACE zif_mono_demo_discount PUBLIC.
  TYPES ty_amount TYPE decfloat34.
  METHODS apply
    IMPORTING
      amount        TYPE ty_amount
    RETURNING
      VALUE(result) TYPE ty_amount.
  METHODS description
    RETURNING
      VALUE(result) TYPE string.
ENDINTERFACE.
