REPORT zmono_demo_shapes_run.

START-OF-SELECTION.
  DATA shapes TYPE STANDARD TABLE OF REF TO zif_mono_demo_shape WITH EMPTY KEY.
  shapes = VALUE #(
    ( NEW zcl_mono_demo_circle( radius = 1 ) )
    ( NEW zcl_mono_demo_rectangle( width = 3 height = 4 ) )
    ( NEW zcl_mono_demo_circle( radius = '2.5' ) ) ).

  DATA total_area TYPE zif_mono_demo_shape=>ty_measure.
  LOOP AT shapes INTO DATA(shape).
    WRITE / |{ shape->name( ) }: area { round( val = shape->area( ) dec = 2 ) }, perimeter { round( val = shape->perimeter( ) dec = 2 ) }|.
    total_area = total_area + shape->area( ).
  ENDLOOP.
  ULINE.
  WRITE / |Total area: { round( val = total_area dec = 2 ) }|.
