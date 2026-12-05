CLASS zcl_mono_demo_product_repo DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_mono_demo_product_repo.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_mono_demo_product_repo IMPLEMENTATION.
  METHOD zif_mono_demo_product_repo~find.
    SELECT SINGLE * FROM zmono_demo_prod
      WHERE product_id = @product_id
      INTO @result.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_mono_demo_error( text = |Product { product_id } not found| ).
    ENDIF.
  ENDMETHOD.

  METHOD zif_mono_demo_product_repo~find_by_category.
    SELECT * FROM zmono_demo_prod
      WHERE category = @category
        AND active = @abap_true
      ORDER BY product_id
      INTO TABLE @result.
  ENDMETHOD.

  METHOD zif_mono_demo_product_repo~stock.
    SELECT * FROM zmono_demo_stck
      WHERE product_id = @product_id
      ORDER BY warehouse
      INTO TABLE @result.
  ENDMETHOD.
ENDCLASS.

