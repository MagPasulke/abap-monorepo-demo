REPORT zmono_demo_legacy_bookings LINE-SIZE 180.

TABLES: sflight, spfli, sbook.

DEFINE add_counter.
  ADD 1 TO &1.
  ADD &2 TO &3.
END-OF-DEFINITION.

DATA: BEGIN OF gt_stat OCCURS 0,
        carrid    LIKE sflight-carrid,
        connid    LIKE sflight-connid,
        cityfrom  LIKE spfli-cityfrom,
        cityto    LIKE spfli-cityto,
        flights   TYPE i,
        bookings  TYPE i,
        cancelled TYPE i,
        smokers   TYPE i,
        luggage   LIKE sbook-luggweight,
        revenue   LIKE sbook-loccuram,
        occupancy TYPE p DECIMALS 1,
        rating(1) TYPE c,
      END OF gt_stat.

DATA: gt_flight LIKE sflight OCCURS 0 WITH HEADER LINE.
DATA: gt_conn LIKE spfli OCCURS 0 WITH HEADER LINE.
DATA: gs_book LIKE sbook.
DATA: g_seats_max TYPE i.
DATA: g_seats_occ TYPE i.
DATA: g_flights TYPE i.
DATA: g_total LIKE sbook-loccuram.
DATA: g_lines TYPE i.
DATA: g_date(10) TYPE c.
DATA: g_tmp TYPE p DECIMALS 2.
DATA: g_idx TYPE i.

RANGES: r_class FOR sbook-class.

SELECT-OPTIONS: s_carr FOR sflight-carrid,
                s_date FOR sflight-fldate.
PARAMETERS: p_first AS CHECKBOX DEFAULT 'X',
            p_busi AS CHECKBOX DEFAULT 'X',
            p_econ AS CHECKBOX DEFAULT 'X',
            p_cancl AS CHECKBOX DEFAULT space,
            p_min TYPE i DEFAULT 0.

START-OF-SELECTION.
  PERFORM build_class_range.
  PERFORM read_flights.
  PERFORM read_connections.
  PERFORM aggregate.
  PERFORM rate.

END-OF-SELECTION.
  PERFORM output.

FORM build_class_range.
  REFRESH r_class.
  r_class-sign = 'I'.
  r_class-option = 'EQ'.
  IF p_first = 'X'.
    r_class-low = 'F'.
    APPEND r_class.
  ENDIF.
  IF p_busi = 'X'.
    r_class-low = 'C'.
    APPEND r_class.
  ENDIF.
  IF p_econ = 'X'.
    r_class-low = 'Y'.
    APPEND r_class.
  ENDIF.
ENDFORM.

FORM read_flights.
  SELECT * FROM sflight INTO TABLE gt_flight
    WHERE carrid IN s_carr
      AND fldate IN s_date.
  DESCRIBE TABLE gt_flight LINES g_lines.
  IF g_lines = 0.
    MESSAGE s001(00) WITH 'No flights found'.
    STOP.
  ENDIF.
ENDFORM.

FORM read_connections.
  LOOP AT gt_flight.
    READ TABLE gt_conn WITH KEY carrid = gt_flight-carrid connid = gt_flight-connid.
    IF sy-subrc NE 0.
      SELECT SINGLE * FROM spfli INTO gt_conn
        WHERE carrid = gt_flight-carrid
          AND connid = gt_flight-connid.
      IF sy-subrc = 0.
        APPEND gt_conn.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.

FORM aggregate.
  SORT gt_flight BY carrid connid fldate.
  LOOP AT gt_flight.
    AT NEW connid.
      CLEAR: gt_stat, g_seats_max, g_seats_occ.
      MOVE gt_flight-carrid TO gt_stat-carrid.
      MOVE gt_flight-connid TO gt_stat-connid.
      READ TABLE gt_conn WITH KEY carrid = gt_flight-carrid connid = gt_flight-connid.
      IF sy-subrc = 0.
        MOVE gt_conn-cityfrom TO gt_stat-cityfrom.
        MOVE gt_conn-cityto TO gt_stat-cityto.
      ENDIF.
    ENDAT.

    ADD 1 TO gt_stat-flights.
    g_seats_max = g_seats_max + gt_flight-seatsmax + gt_flight-seatsmax_b + gt_flight-seatsmax_f.
    g_seats_occ = g_seats_occ + gt_flight-seatsocc + gt_flight-seatsocc_b + gt_flight-seatsocc_f.

    SELECT * FROM sbook INTO gs_book
      WHERE carrid = gt_flight-carrid
        AND connid = gt_flight-connid
        AND fldate = gt_flight-fldate
        AND class IN r_class.
      IF gs_book-cancelled = 'X'.
        IF p_cancl = 'X'.
          ADD 1 TO gt_stat-cancelled.
        ENDIF.
        CONTINUE.
      ENDIF.
      add_counter gt_stat-bookings gs_book-loccuram gt_stat-revenue.
      IF gs_book-smoker = 'X'.
        ADD 1 TO gt_stat-smokers.
      ENDIF.
      IF gs_book-wunit = 'KG'.
        ADD gs_book-luggweight TO gt_stat-luggage.
      ELSEIF gs_book-wunit = 'LB'.
        g_tmp = gs_book-luggweight * '0.4536'.
        ADD g_tmp TO gt_stat-luggage.
      ENDIF.
    ENDSELECT.

    AT END OF connid.
      IF g_seats_max > 0.
        gt_stat-occupancy = g_seats_occ * 100 / g_seats_max.
      ENDIF.
      IF gt_stat-bookings >= p_min.
        APPEND gt_stat.
      ENDIF.
    ENDAT.
  ENDLOOP.
ENDFORM.

FORM rate.
  LOOP AT gt_stat.
    g_idx = sy-tabix.
    IF gt_stat-occupancy >= 90.
      IF gt_stat-revenue > 100000.
        gt_stat-rating = 'A'.
      ELSE.
        gt_stat-rating = 'B'.
      ENDIF.
    ELSEIF gt_stat-occupancy >= 70.
      IF gt_stat-cancelled > gt_stat-bookings / 10.
        gt_stat-rating = 'C'.
      ELSE.
        gt_stat-rating = 'B'.
      ENDIF.
    ELSEIF gt_stat-occupancy >= 40.
      gt_stat-rating = 'C'.
    ELSE.
      IF gt_stat-flights > 10.
        gt_stat-rating = 'E'.
      ELSE.
        gt_stat-rating = 'D'.
      ENDIF.
    ENDIF.
    MODIFY gt_stat INDEX g_idx.
  ENDLOOP.
ENDFORM.

FORM output.
  DATA: l_color TYPE i.

  g_date = zcl_mono_demo_utils=>format_date( sy-datum ).
  WRITE: / 'Booking statistics', g_date.
  ULINE.
  SORT gt_stat BY carrid connid.
  LOOP AT gt_stat.
    CASE gt_stat-rating.
      WHEN 'A'.
        l_color = 5.
      WHEN 'B'.
        l_color = 4.
      WHEN 'C'.
        l_color = 3.
      WHEN OTHERS.
        l_color = 6.
    ENDCASE.
    FORMAT COLOR = l_color.
    WRITE: / gt_stat-carrid, gt_stat-connid, gt_stat-cityfrom(15), gt_stat-cityto(15),
             gt_stat-flights, gt_stat-bookings, gt_stat-cancelled,
             gt_stat-occupancy, gt_stat-revenue, gt_stat-rating.
    FORMAT COLOR OFF.
    ADD gt_stat-revenue TO g_total.
    ADD gt_stat-flights TO g_flights.
  ENDLOOP.
  ULINE.
  WRITE: / 'Flights:', g_flights, 'Revenue:', g_total.
  zcl_mono_demo_utils=>log( 'Booking statistics printed' ).
ENDFORM.
