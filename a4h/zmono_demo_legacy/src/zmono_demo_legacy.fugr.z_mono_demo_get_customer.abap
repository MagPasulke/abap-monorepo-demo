FUNCTION z_mono_demo_get_customer.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_ID) TYPE  SCUSTOM-ID
*"     VALUE(I_WITH_CANCELLED) TYPE  C DEFAULT SPACE
*"  EXPORTING
*"     VALUE(E_CUSTOMER) TYPE  SCUSTOM
*"     VALUE(E_COUNT) TYPE  I
*"  TABLES
*"      T_BOOKINGS STRUCTURE  SBOOK OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"      NO_BOOKINGS
*"----------------------------------------------------------------------
  DATA: l_subrc LIKE sy-subrc.

  CLEAR e_customer.
  REFRESH t_bookings.

  SELECT SINGLE * FROM scustom INTO e_customer WHERE id = i_id.
  l_subrc = sy-subrc.
  IF l_subrc NE 0.
    RAISE not_found.
  ENDIF.

  IF i_with_cancelled EQ 'X'.
    SELECT * FROM sbook INTO TABLE t_bookings WHERE customid = i_id.
  ELSE.
    SELECT * FROM sbook INTO TABLE t_bookings
      WHERE customid = i_id
        AND cancelled = space.
  ENDIF.

  DESCRIBE TABLE t_bookings LINES e_count.
  IF e_count EQ 0.
    RAISE no_bookings.
  ENDIF.

ENDFUNCTION.
