CLASS zcl_mono_demo_rectangle DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_shape.
    METHODS constructor
      IMPORTING
        width  TYPE zif_mono_demo_shape=>ty_measure
        height TYPE zif_mono_demo_shape=>ty_measure.
  PRIVATE SECTION.
    DATA width TYPE zif_mono_demo_shape=>ty_measure.
    DATA height TYPE zif_mono_demo_shape=>ty_measure.
ENDCLASS.

CLASS zcl_mono_demo_rectangle IMPLEMENTATION.
  METHOD constructor.
    me->width = width.
    me->height = height.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~name.
    result = |Rectangle ({ width }x{ height })|.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~area.
    result = width * height.
  ENDMETHOD.

  METHOD zif_mono_demo_shape~perimeter.
    result = 2 * ( width + height ).
  ENDMETHOD.
ENDCLASS.
