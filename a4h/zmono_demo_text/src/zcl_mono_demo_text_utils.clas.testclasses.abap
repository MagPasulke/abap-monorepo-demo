CLASS ltcl_text_utils DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS reverses_text FOR TESTING.
    METHODS detects_palindrome FOR TESTING.
    METHODS rejects_non_palindrome FOR TESTING.
    METHODS counts_words FOR TESTING.
    METHODS counts_no_words_in_blank_text FOR TESTING.
ENDCLASS.

CLASS ltcl_text_utils IMPLEMENTATION.
  METHOD reverses_text.
    cl_abap_unit_assert=>assert_equals( exp = `cba` act = zcl_mono_demo_text_utils=>reverse_text( `abc` ) ).
  ENDMETHOD.

  METHOD detects_palindrome.
    cl_abap_unit_assert=>assert_true( zcl_mono_demo_text_utils=>is_palindrome( `A man, a plan, a canal: Panama` ) ).
  ENDMETHOD.

  METHOD rejects_non_palindrome.
    cl_abap_unit_assert=>assert_false( zcl_mono_demo_text_utils=>is_palindrome( `abap` ) ).
  ENDMETHOD.

  METHOD counts_words.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = zcl_mono_demo_text_utils=>count_words( `  one  two three ` ) ).
  ENDMETHOD.

  METHOD counts_no_words_in_blank_text.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = zcl_mono_demo_text_utils=>count_words( `   ` ) ).
  ENDMETHOD.
ENDCLASS.
