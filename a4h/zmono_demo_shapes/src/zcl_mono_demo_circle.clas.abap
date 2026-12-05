CLASS zcl_mono_demo_circle DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_shape.
    METHODS constructor
      IMPORTING
        radius TYPE zif_mono_demo_shape=>ty_measure.
  PRIVATE SECTION.
    CONSTANTS pi TYPE zif_mono_demo_shape=>ty_measure VALUE '3.14159265358979'.
    DATA radius TYPE zif_mono_demo_shape=>ty_measure.
ENDCLASS.

CLASS zcl_mono_demo_circle IMPLEMENTATION.
  METHOD constructor.
    me->radius = radius.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~name.
    result = |Circle (r={ radius })|.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~area.
    result = pi * radius * radius.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~perimeter.
    result = 2 * pi * radius.
  ENDMETHOD.
ENDCLASS.
