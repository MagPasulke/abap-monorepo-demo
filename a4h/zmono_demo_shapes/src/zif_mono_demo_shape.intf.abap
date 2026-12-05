INTERFACE zif_mono_demo_shape PUBLIC.
  TYPES ty_measure TYPE decfloat34.
  METHODS name RETURNING VALUE(result) TYPE string.
  METHODS area RETURNING VALUE(result) TYPE ty_measure.
  METHODS perimeter RETURNING VALUE(result) TYPE ty_measure.
ENDINTERFACE.
