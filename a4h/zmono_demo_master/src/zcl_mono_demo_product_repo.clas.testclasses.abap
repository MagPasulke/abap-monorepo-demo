CLASS ltcl_product_repo DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CLASS-DATA environment TYPE REF TO if_osql_test_environment.
    DATA cut TYPE REF TO zif_mono_demo_product_repo.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS finds_existing_product FOR TESTING RAISING cx_static_check.
    METHODS raises_for_unknown_product FOR TESTING.
    METHODS lists_active_of_category FOR TESTING.
    METHODS reads_stock_per_warehouse FOR TESTING.
ENDCLASS.

CLASS ltcl_product_repo IMPLEMENTATION.
  METHOD class_setup.
    environment = cl_osql_test_environment=>create( i_dependency_list = VALUE #( ( 'ZMONO_DEMO_PROD' ) ( 'ZMONO_DEMO_STCK' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    environment->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA products TYPE STANDARD TABLE OF zmono_demo_prod WITH EMPTY KEY.
    DATA stocks TYPE STANDARD TABLE OF zmono_demo_stck WITH EMPTY KEY.

    environment->clear_doubles( ).
    products = VALUE #(
      ( product_id = 'P100' description = 'Desk lamp' category = 'HOME' list_price = '29.90' active = abap_true )
      ( product_id = 'P200' description = 'Office chair' category = 'OFFICE' list_price = '149.00' active = abap_true )
      ( product_id = 'P300' description = 'Floor lamp' category = 'HOME' list_price = '89.00' active = abap_false ) ).
    environment->insert_test_data( products ).
    stocks = VALUE #(
      ( product_id = 'P100' warehouse = 'W002' quantity = 5 )
      ( product_id = 'P100' warehouse = 'W001' quantity = 12 reserved = 2 ) ).
    environment->insert_test_data( stocks ).
    cut = NEW zcl_mono_demo_product_repo( ).
  ENDMETHOD.

  METHOD finds_existing_product.
    DATA(product) = cut->find( 'P200' ).
    cl_abap_unit_assert=>assert_equals( exp = 'Office chair' act = product-description ).
  ENDMETHOD.

  METHOD raises_for_unknown_product.
    TRY.
        cut->find( 'P999' ).
        cl_abap_unit_assert=>fail( 'Exception expected' ).
      CATCH zcx_mono_demo_error INTO DATA(error).
        cl_abap_unit_assert=>assert_char_cp( exp = '*P999*' act = error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD lists_active_of_category.
    DATA(products) = cut->find_by_category( 'HOME' ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( products ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'P100' act = products[ 1 ]-product_id ).
  ENDMETHOD.

  METHOD reads_stock_per_warehouse.
    DATA(stocks) = cut->stock( 'P100' ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( stocks ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'W001' act = stocks[ 1 ]-warehouse ).
  ENDMETHOD.
ENDCLASS.
