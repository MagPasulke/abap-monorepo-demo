TABLES: zmono_demo_prod, zmono_demo_stck.

DATA: BEGIN OF gt_prod OCCURS 0.
        INCLUDE STRUCTURE zmono_demo_prod.
DATA:   stock    TYPE i,
        reserved TYPE i,
        action(1) TYPE c,
        msg(60)  TYPE c,
      END OF gt_prod.

DATA: gt_stock LIKE zmono_demo_stck OCCURS 0 WITH HEADER LINE.
DATA: gt_upload(250) TYPE c OCCURS 0 WITH HEADER LINE.
DATA: g_inserted TYPE i.
DATA: g_updated TYPE i.
DATA: g_deleted TYPE i.
DATA: g_errors TYPE i.
DATA: g_answer TYPE c.
DATA: g_field(40) TYPE c.
DATA: g_value(40) TYPE c.
DATA: g_price(20) TYPE c.
DATA: g_tabix LIKE sy-tabix.

CONSTANTS: c_insert TYPE c VALUE 'I',
           c_update TYPE c VALUE 'U',
           c_delete TYPE c VALUE 'D'.

SELECT-OPTIONS: s_prod FOR zmono_demo_prod-product_id,
                s_cat FOR zmono_demo_prod-category.
PARAMETERS: p_list RADIOBUTTON GROUP mode DEFAULT 'X',
            p_upl RADIOBUTTON GROUP mode,
            p_deact RADIOBUTTON GROUP mode,
            p_file LIKE rlgrap-filename DEFAULT 'C:\temp\products.csv',
            p_test AS CHECKBOX DEFAULT 'X'.
