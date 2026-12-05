FUNCTION z_mono_demo_carrier_revenue.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_FROM) LIKE  SY-DATUM
*"     VALUE(I_TO) LIKE  SY-DATUM
*"     VALUE(I_CARRID) TYPE  SFLIGHT-CARRID DEFAULT SPACE
*"  EXPORTING
*"     VALUE(E_TOTAL) TYPE  SFLIGHT-PAYMENTSUM
*"     VALUE(E_FLIGHTS) TYPE  I
*"  TABLES
*"      T_CARRIERS STRUCTURE  SCARR OPTIONAL
*"  EXCEPTIONS
*"      NO_DATA
*"----------------------------------------------------------------------
  DATA: BEGIN OF lt_sum OCCURS 0,
          carrid  LIKE sflight-carrid,
          revenue LIKE sflight-paymentsum,
          seats   TYPE i,
        END OF lt_sum.
  DATA: ls_flight LIKE sflight.
  DATA: l_count TYPE i.
  DATA: l_occupancy TYPE p DECIMALS 2.

  CLEAR: e_total, e_flights.
  REFRESH: lt_sum, t_carriers.

  IF i_carrid IS INITIAL.
    SELECT * FROM sflight INTO ls_flight
      WHERE fldate BETWEEN i_from AND i_to
      ORDER BY carrid fldate.
      ON CHANGE OF ls_flight-carrid.
        l_count = l_count + 1.
      ENDON.
      MOVE ls_flight-carrid TO lt_sum-carrid.
      MOVE ls_flight-paymentsum TO lt_sum-revenue.
      MOVE ls_flight-seatsocc TO lt_sum-seats.
      COLLECT lt_sum.
      ADD 1 TO e_flights.
    ENDSELECT.
  ELSE.
    SELECT * FROM sflight INTO ls_flight
      WHERE carrid = i_carrid
        AND fldate BETWEEN i_from AND i_to.
      MOVE ls_flight-carrid TO lt_sum-carrid.
      MOVE ls_flight-paymentsum TO lt_sum-revenue.
      MOVE ls_flight-seatsocc TO lt_sum-seats.
      COLLECT lt_sum.
      ADD 1 TO e_flights.
      IF ls_flight-seatsmax > 0.
        l_occupancy = ls_flight-seatsocc * 100 / ls_flight-seatsmax.
        IF l_occupancy < 20.
          WRITE: / ls_flight-carrid, ls_flight-connid, ls_flight-fldate, l_occupancy.
        ENDIF.
      ENDIF.
    ENDSELECT.
  ENDIF.

  IF e_flights EQ 0.
    RAISE no_data.
  ENDIF.

  SORT lt_sum BY revenue DESCENDING.
  LOOP AT lt_sum.
    ADD lt_sum-revenue TO e_total.
    SELECT SINGLE * FROM scarr INTO t_carriers WHERE carrid = lt_sum-carrid.
    IF sy-subrc EQ 0.
      APPEND t_carriers.
    ENDIF.
  ENDLOOP.

ENDFUNCTION.
