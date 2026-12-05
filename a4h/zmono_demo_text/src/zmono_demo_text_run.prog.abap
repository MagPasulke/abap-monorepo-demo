REPORT zmono_demo_text_run.

PARAMETERS p_text TYPE string LOWER CASE DEFAULT 'A man a plan a canal Panama'.

START-OF-SELECTION.
  WRITE / |Text:       { p_text }|.
  WRITE / |Reversed:   { zcl_mono_demo_text_utils=>reverse_text( p_text ) }|.
  WRITE / |Words:      { zcl_mono_demo_text_utils=>count_words( p_text ) }|.
  WRITE / |Palindrome: { COND #( WHEN zcl_mono_demo_text_utils=>is_palindrome( p_text ) = abap_true THEN 'yes' ELSE 'no' ) }|.
