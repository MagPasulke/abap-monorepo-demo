INTERFACE zif_mono_demo_product_repo PUBLIC.
  TYPES ty_product TYPE zmono_demo_prod.
  TYPES ty_products TYPE STANDARD TABLE OF ty_product WITH EMPTY KEY.
  TYPES ty_stock TYPE zmono_demo_stck.
  TYPES ty_stocks TYPE STANDARD TABLE OF ty_stock WITH EMPTY KEY.

  METHODS find
    IMPORTING
      product_id    TYPE zmono_demo_product_id
    RETURNING
      VALUE(result) TYPE ty_product
    RAISING
      zcx_mono_demo_error.
  METHODS find_by_category
    IMPORTING
      category      TYPE ty_product-category
    RETURNING
      VALUE(result) TYPE ty_products.
  METHODS stock
    IMPORTING
      product_id    TYPE zmono_demo_product_id
    RETURNING
      VALUE(result) TYPE ty_stocks.
ENDINTERFACE.
