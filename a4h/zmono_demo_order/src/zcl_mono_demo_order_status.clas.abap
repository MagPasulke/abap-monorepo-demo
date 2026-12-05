CLASS zcl_mono_demo_order_status DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF status,
        new       TYPE zmono_demo_status VALUE 'NW',
        confirmed TYPE zmono_demo_status VALUE 'CF',
        shipped   TYPE zmono_demo_status VALUE 'SH',
        invoiced  TYPE zmono_demo_status VALUE 'IN',
        cancelled TYPE zmono_demo_status VALUE 'CL',
      END OF status.

    METHODS constructor
      IMPORTING
        initial TYPE zmono_demo_status DEFAULT status-new.
    METHODS current
      RETURNING
        VALUE(result) TYPE zmono_demo_status.
    METHODS can_change_to
      IMPORTING
        target        TYPE zmono_demo_status
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS change_to
      IMPORTING
        target TYPE zmono_demo_status
      RAISING
        zcx_mono_demo_order_error.
    METHODS is_final
      RETURNING
        VALUE(result) TYPE abap_bool.
    METHODS is_editable
      RETURNING
        VALUE(result) TYPE abap_bool.
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_transition,
        from TYPE zmono_demo_status,
        to   TYPE zmono_demo_status,
      END OF ty_transition,
      ty_transitions TYPE SORTED TABLE OF ty_transition WITH UNIQUE KEY from to.

    DATA value TYPE zmono_demo_status.
    DATA transitions TYPE ty_transitions.
ENDCLASS.

CLASS zcl_mono_demo_order_status IMPLEMENTATION.
  METHOD constructor.
    value = initial.
    transitions = VALUE #(
      ( from = status-new       to = status-confirmed )
      ( from = status-new       to = status-cancelled )
      ( from = status-confirmed to = status-shipped )
      ( from = status-confirmed to = status-cancelled )
      ( from = status-shipped   to = status-invoiced ) ).
  ENDMETHOD.

  METHOD current.
    result = value.
  ENDMETHOD.

  METHOD can_change_to.
    result = xsdbool( line_exists( transitions[ from = value to = target ] ) ).
  ENDMETHOD.

  METHOD change_to.
    IF can_change_to( target ) = abap_false.
      RAISE EXCEPTION NEW zcx_mono_demo_order_error( text = |Status change { value } -> { target } not allowed| ).
    ENDIF.
    value = target.
  ENDMETHOD.

  METHOD is_final.
    result = xsdbool( value = status-invoiced OR value = status-cancelled ).
  ENDMETHOD.

  METHOD is_editable.
    result = xsdbool( value = status-new ).
  ENDMETHOD.
ENDCLASS.

