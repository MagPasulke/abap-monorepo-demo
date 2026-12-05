REPORT zmono_demo_calc_run.

PARAMETERS:
  p_a  TYPE zif_mono_demo_calculator=>ty_number DEFAULT 10,
  p_op TYPE c LENGTH 1 DEFAULT '/',
  p_b  TYPE zif_mono_demo_calculator=>ty_number DEFAULT 4.

START-OF-SELECTION.
  DATA(calculator) = CAST zif_mono_demo_calculator( NEW zcl_mono_demo_calculator( ) ).
  TRY.
      DATA(result) = SWITCH #( p_op
        WHEN '+' THEN calculator->add( a = p_a b = p_b )
        WHEN '-' THEN calculator->subtract( a = p_a b = p_b )
        WHEN '*' THEN calculator->multiply( a = p_a b = p_b )
        WHEN '/' THEN calculator->divide( a = p_a b = p_b ) ).
      WRITE / |{ p_a } { p_op } { p_b } = { result }|.
    CATCH zcx_mono_demo_div_by_zero INTO DATA(error).
      WRITE / error->get_text( ).
  ENDTRY.
