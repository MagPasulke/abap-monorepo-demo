CLASS zcl_mono_demo_invoice_printer DEFINITION PUBLIC CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS render
      IMPORTING io_invoice     TYPE REF TO zcl_mono_demo_invoice
      RETURNING VALUE(rt_text) TYPE string_table.
    METHODS render_summary
      IMPORTING it_invoices    TYPE zcl_mono_demo_billing_run=>ty_invoices
      RETURNING VALUE(rt_text) TYPE string_table.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS c_width TYPE i VALUE 60.
    METHODS header
      IMPORTING io_invoice     TYPE REF TO zcl_mono_demo_invoice
      RETURNING VALUE(rt_text) TYPE string_table.
    METHODS separator
      RETURNING VALUE(rv_text) TYPE string.
ENDCLASS.

CLASS zcl_mono_demo_invoice_printer IMPLEMENTATION.
  METHOD render.
    DATA ls_line TYPE zcl_mono_demo_invoice=>ty_line.
    DATA ls_product TYPE zmono_demo_prod.
    DATA lv_text TYPE string.

    rt_text = header( io_invoice ).
    LOOP AT io_invoice->get_lines( ) INTO ls_line.
      ls_product = zcl_mono_demo_utils=>get_product( ls_line-product_id ).
      IF ls_product-description IS INITIAL.
        ls_product-description = ls_line-product_id.
      ENDIF.
      lv_text = |{ ls_line-quantity WIDTH = 5 ALIGN = RIGHT } { ls_product-description WIDTH = 30 }| &&
                |{ zcl_mono_demo_utils=>format_amount( ls_line-unit_price ) WIDTH = 12 ALIGN = RIGHT }| &&
                |{ zcl_mono_demo_utils=>format_amount( ls_line-net ) WIDTH = 12 ALIGN = RIGHT }|.
      APPEND lv_text TO rt_text.
    ENDLOOP.
    APPEND separator( ) TO rt_text.
    APPEND |{ 'Net' WIDTH = 48 }{ zcl_mono_demo_utils=>format_amount( io_invoice->net_total( ) ) WIDTH = 12 ALIGN = RIGHT }| TO rt_text.
    APPEND |{ 'VAT' WIDTH = 48 }{ zcl_mono_demo_utils=>format_amount( io_invoice->tax_total( ) ) WIDTH = 12 ALIGN = RIGHT }| TO rt_text.
    APPEND |{ 'Total' WIDTH = 48 }{ zcl_mono_demo_utils=>format_amount( io_invoice->gross_total( ) ) WIDTH = 12 ALIGN = RIGHT }| TO rt_text.
    APPEND separator( ) TO rt_text.
    APPEND |Status: { zcl_mono_demo_utils=>status_text( io_invoice->status( ) ) }| TO rt_text.
  ENDMETHOD.

  METHOD render_summary.
    DATA lo_invoice TYPE REF TO zcl_mono_demo_invoice.
    DATA lv_total TYPE zmono_demo_amount.

    APPEND |Invoices: { lines( it_invoices ) }| TO rt_text.
    LOOP AT it_invoices INTO lo_invoice.
      APPEND |{ lo_invoice->invoice_id( ) } { zcl_mono_demo_utils=>get_customer_name( lo_invoice->customer_id( ) ) WIDTH = 30 }| &&
             |{ zcl_mono_demo_utils=>format_amount( lo_invoice->gross_total( ) ) WIDTH = 15 ALIGN = RIGHT }| TO rt_text.
      lv_total = lv_total + lo_invoice->gross_total( ).
    ENDLOOP.
    APPEND separator( ) TO rt_text.
    APPEND |{ 'Sum' WIDTH = 41 }{ zcl_mono_demo_utils=>format_amount( lv_total ) WIDTH = 15 ALIGN = RIGHT }| TO rt_text.
  ENDMETHOD.

  METHOD header.
    DATA lv_first TYPE string.
    DATA lv_last TYPE string.

    zcl_mono_demo_utils=>split_name( EXPORTING iv_name  = zcl_mono_demo_utils=>get_customer_name( io_invoice->customer_id( ) )
                                     IMPORTING ev_first = lv_first
                                               ev_last  = lv_last ).
    APPEND separator( ) TO rt_text.
    APPEND |Invoice { io_invoice->invoice_id( ) }    Date { zcl_mono_demo_utils=>format_date( sy-datum ) }| TO rt_text.
    APPEND |Customer { io_invoice->customer_id( ) }: { lv_last }, { lv_first }| TO rt_text.
    APPEND separator( ) TO rt_text.
  ENDMETHOD.

  METHOD separator.
    rv_text = repeat( val = '-' occ = c_width ).
  ENDMETHOD.
ENDCLASS.

