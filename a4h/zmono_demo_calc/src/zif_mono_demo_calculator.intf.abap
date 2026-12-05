INTERFACE zif_mono_demo_calculator PUBLIC.
  TYPES ty_number TYPE decfloat34.
  METHODS add IMPORTING a TYPE ty_number b TYPE ty_number RETURNING VALUE(result) TYPE ty_number.
  METHODS subtract IMPORTING a TYPE ty_number b TYPE ty_number RETURNING VALUE(result) TYPE ty_number.
  METHODS multiply IMPORTING a TYPE ty_number b TYPE ty_number RETURNING VALUE(result) TYPE ty_number.
  METHODS divide IMPORTING a TYPE ty_number b TYPE ty_number RETURNING VALUE(result) TYPE ty_number
    RAISING zcx_mono_demo_div_by_zero.
ENDINTERFACE.
