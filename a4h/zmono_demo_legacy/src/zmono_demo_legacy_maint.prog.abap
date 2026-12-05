REPORT zmono_demo_legacy_maint LINE-SIZE 140.

INCLUDE zmono_demo_legacy_maint_top.
INCLUDE zmono_demo_legacy_maint_f01.

START-OF-SELECTION.
  IF p_upl = 'X'.
    PERFORM upload_file.
    PERFORM parse_upload.
    PERFORM post_upload.
  ELSE.
    PERFORM read_products.
    IF p_deact = 'X'.
      PERFORM deactivate_products.
    ENDIF.
  ENDIF.

END-OF-SELECTION.
  IF p_list = 'X'.
    PERFORM list_products.
  ELSE.
    PERFORM protocol.
  ENDIF.
