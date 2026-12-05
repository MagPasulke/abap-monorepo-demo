INTERFACE zif_mono_demo_constants PUBLIC.
  CONSTANTS c_company TYPE string VALUE 'Mono Home & Office GmbH'.
  CONSTANTS c_currency TYPE c LENGTH 5 VALUE 'EUR'.
  CONSTANTS c_country TYPE char3 VALUE 'DE'.
  CONSTANTS c_default_warehouse TYPE zmono_demo_warehouse VALUE 'W001'.
  CONSTANTS c_return_warehouse TYPE zmono_demo_warehouse VALUE 'W900'.
  CONSTANTS c_max_discount TYPE i VALUE 50.
  CONSTANTS c_min_margin TYPE i VALUE 60.
  CONSTANTS c_payment_days_private TYPE i VALUE 14.
  CONSTANTS c_payment_days_business TYPE i VALUE 30.
  CONSTANTS c_free_freight_from TYPE p LENGTH 8 DECIMALS 2 VALUE '150.00'.
  CONSTANTS:
    BEGIN OF c_category,
      home   TYPE char10 VALUE 'HOME',
      office TYPE char10 VALUE 'OFFICE',
      garden TYPE char10 VALUE 'GARDEN',
    END OF c_category.
  CONSTANTS:
    BEGIN OF c_group,
      vip         TYPE char2 VALUE 'VI',
      key_account TYPE char2 VALUE 'KA',
      reseller    TYPE char2 VALUE 'RE',
      business    TYPE char2 VALUE 'BU',
      private     TYPE char2 VALUE 'PR',
    END OF c_group.
ENDINTERFACE.
