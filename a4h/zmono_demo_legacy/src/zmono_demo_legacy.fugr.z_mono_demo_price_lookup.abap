FUNCTION z_mono_demo_price_lookup.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_PRODUCT) TYPE  ZMONO_DEMO_PRODUCT_ID
*"     VALUE(I_CUSTOMER) TYPE  ZMONO_DEMO_CUSTOMER_ID OPTIONAL
*"     VALUE(I_QUANTITY) TYPE  I DEFAULT 1
*"  EXPORTING
*"     VALUE(E_LIST_PRICE) TYPE  ZMONO_DEMO_AMOUNT
*"     VALUE(E_NET_PRICE) TYPE  ZMONO_DEMO_AMOUNT
*"     VALUE(E_STOCK) TYPE  I
*"     VALUE(E_TEXT) TYPE  STRING
*"  EXCEPTIONS
*"      UNKNOWN_PRODUCT
*"----------------------------------------------------------------------
  DATA: ls_prod TYPE zmono_demo_prod.

  ls_prod = zcl_mono_demo_utils=>get_product( i_product ).
  IF ls_prod IS INITIAL.
    RAISE unknown_product.
  ENDIF.

  MOVE ls_prod-list_price TO e_list_price.
  e_net_price = zcl_mono_demo_utils=>get_net_price( iv_product_id  = i_product
                                                    iv_customer_id = i_customer
                                                    iv_quantity    = i_quantity ).
  e_stock = zcl_mono_demo_utils=>get_available_stock( i_product ).
  CONCATENATE ls_prod-description '/' ls_prod-category INTO e_text SEPARATED BY space.

ENDFUNCTION.
