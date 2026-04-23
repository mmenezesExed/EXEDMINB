   PRIVATE SECTION.

     TYPES: BEGIN OF y_rg_supplier,
              sign   TYPE ddsign,
              option TYPE ddoption,
              low    TYPE I_PurchaseOrderAPI01-Supplier,
              high   TYPE I_PurchaseOrderAPI01-Supplier,
            END OF y_rg_supplier.

     TYPES tt_rangesupplier TYPE TABLE OF y_rg_supplier WITH EMPTY KEY.

     METHODS get_tax_from_response
       IMPORTING
         iv_json         TYPE string
         iv_lineid       TYPE /exedminb/i_nfemonitori-itemnfe
         iv_taxtype      TYPE string
       RETURNING
         VALUE(rv_value) TYPE wrbtr.
