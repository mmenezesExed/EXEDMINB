   METHOD executar_miro.
     TYPES:
       " Estrutura para os dados de Nota Fiscal Brasil
       BEGIN OF ty_br_nfe,
         br_nfauthentication_date   TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nfauthentication_date,
         br_nfauthentication_time   TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nfauthentication_time,
         br_nfauthzn_protocol_numbe TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nfauthzn_protocol_numbe,
         br_nfauthzn_protocol_num_2 TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nfauthzn_protocol_num_2,
         br_nfe_random_number       TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nfe_random_number,
         br_nftype                  TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nftype,
         br_nota_fiscal             TYPE /exedminb/sc_api_supplinv_proc=>tys_a_br_supplier_invoice_nf_2-br_nota_fiscal,
       END OF ty_br_nfe,

       " Estrutura para os Itens do Pedido (Purchase Order Items)
       BEGIN OF ty_po_item,
         supplier_invoice_item      TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-supplier_invoice_item,
         purchase_order             TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-purchase_order,
         purchase_order_item        TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-purchase_order_item,
         reference_document         TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-reference_document,
         reference_document_fiscal  TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-reference_document_fiscal,
         reference_document_item    TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-reference_document_item,
         tax_code                   TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-tax_code,
         quantity_in_purchase_order TYPE string,
         supplier_invoice_item_amou TYPE string,
         document_currency          TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-document_currency,
         "purchase_order_qty_unit_is type /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-purchase_order_qty_unit_is,
         purchase_order_qty_unit_sa TYPE /exedminb/sc_api_supplinv_proc=>tys_a_suplr_invc_item_pur_or_2-purchase_order_qty_unit_sa,
       END OF ty_po_item,
       tt_po_items TYPE STANDARD TABLE OF ty_po_item WITH EMPTY KEY,

       " Estrutura Principal (Header)
       BEGIN OF ty_business_data,
         company_code               TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-company_code,
         document_currency          TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-document_currency,
         document_date              TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-document_date,
         invoice_gross_amount       TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-invoice_gross_amount,
         invoicing_party            TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-invoicing_party,
         posting_date               TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-posting_date,
         supplier_invoice_idby_invc TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-supplier_invoice_idby_invc,
         accounting_document_type   TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-accounting_document_type,
         tax_is_calculated_automati TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-tax_is_calculated_automati,
         direct_quoted_exchange_rat TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-direct_quoted_exchange_rat,
         document_header_text       TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-document_header_text,
         payment_terms              TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-payment_terms,
         unplanned_delivery_cost_ta TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-unplanned_delivery_cost_ta,
         unplnd_deliv_cost_tax_juri TYPE /exedminb/sc_api_supplinv_proc=>tys_a_supplier_invoice_type-unplnd_deliv_cost_tax_juri,
         to_br_supplier_invoice_nfd TYPE ty_br_nfe,
         to_suplr_invc_item_pur_ord TYPE tt_po_items,
       END OF ty_business_data.


     DATA:
       ls_business_data        TYPE ty_business_data,
       ls_business_data_result TYPE ty_business_data,
       lo_http_client          TYPE REF TO if_web_http_client,
       lo_client_proxy         TYPE REF TO /iwbep/if_cp_client_proxy,
       lo_request              TYPE REF TO /iwbep/if_cp_request_create,
       lo_response             TYPE REF TO /iwbep/if_cp_response_create.


     TRY.
         DATA(fiscal_year) = cl_abap_context_info=>get_system_date( ).
         fiscal_year = fiscal_year(4).

         DATA(lv_timestamp) = cl_abap_tstmp=>utclong2tstmp_short( is_header-DataEmissao ).

         cl_abap_tstmp=>systemtstmp_utc2syst(
           EXPORTING
             utc_tstmp = lv_timestamp
           IMPORTING
             syst_date = DATA(lv_DataEmissao_date)
             syst_time = DATA(lv_DataEmissao_time)
         ).

         SELECT SINGLE FROM /EXEDMINB/I_NFEProtocolo
             FIELDS dhRecbto, nProt
             WHERE id EQ @is_header-ChaveNFe
             INTO @DATA(ls_protocolo).

         IF ls_protocolo-dhRecbto IS NOT INITIAL.
           lv_timestamp = cl_abap_tstmp=>utclong2tstmp_short( ls_protocolo-dhRecbto ).

           cl_abap_tstmp=>systemtstmp_utc2syst(
             EXPORTING
               utc_tstmp = lv_timestamp
             IMPORTING
               syst_date = DATA(lv_dhRecbto_date)
               syst_time = DATA(lv_dhRecbto_time)
           ).
         ENDIF.

         SELECT FROM  I_PurchaseOrderAPI01 AS _po
           INNER JOIN I_PurchaseOrderItemAPI01 AS _poi ON _po~PurchaseOrder EQ _poi~PurchaseOrder
            LEFT JOIN I_PurchaseOrderHistoryAPI01 AS _poih ON _poi~PurchaseOrder EQ _poih~PurchaseOrder
                                                         AND _poi~PurchaseOrderItem EQ _poih~PurchaseOrderItem
                                                         AND _poih~PurchasingHistoryCategory EQ 'E'
           FIELDS _po~PurchaseOrder,
                  _po~CompanyCode,
                  _po~DocumentCurrency,
                  _po~Supplier,
                  _po~ExchangeRate,
                  _po~PaymentTerms,

                  _poi~PurchaseOrderItem,
                  _poi~TaxCode,
                  _poi~NetAmount,

                  _poih~PurchasingHistoryDocument,
                  _poih~PurchasingHistoryDocumentYear,
                  _poih~PurchasingHistoryDocumentItem,
                  _poih~Quantity,
                  _poih~Currency,
                  _poih~PurchaseOrderQuantityUnit
           FOR ALL ENTRIES IN @it_items
           WHERE _poi~PurchaseOrder = @it_items-Pedido
             AND _poi~PurchaseOrderItem = @it_items-ItemPedido
           INTO TABLE @DATA(lt_PurchaseOrderItemsDatas).

         IF lt_PurchaseOrderItemsDatas IS INITIAL.
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %action-etapa_800 = if_abap_behv=>mk-on ) ).
           reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                              %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                           text = 'Nenhuma informação do pedido encontrado!' ) ) ).

           RETURN.
         ENDIF.

         DATA(numeronfe) = is_header-NumeroNFe.
         DATA(Serie) = is_header-Serie.

         SHIFT numeronfe LEFT DELETING LEADING '0'.
         SHIFT Serie LEFT DELETING LEADING '0'.
         CONDENSE numeronfe NO-GAPS.
         CONDENSE Serie NO-GAPS.

*       Prepare business data
         ls_business_data = VALUE #(
             Company_code                = lt_PurchaseOrderItemsDatas[ 1 ]-Companycode
             document_currency           = lt_PurchaseOrderItemsDatas[ 1 ]-DocumentCurrency
             document_date               = lcl_tools=>convert_abap_timestamp_2_epoch( iv_date = lv_DataEmissao_date )
             invoice_gross_amount        = is_header-ValorTotalNFe
             invoicing_party             = lt_PurchaseOrderItemsDatas[ 1 ]-Supplier
             posting_date                = lcl_tools=>convert_abap_timestamp_2_epoch( iv_date = cl_abap_context_info=>get_system_date( ) )
             supplier_invoice_idby_invc  = |{ numeronfe }-{ Serie }|
             accounting_document_type    = 'RE'
             tax_is_calculated_automati  = abap_true
             direct_quoted_exchange_rat  = lt_PurchaseOrderItemsDatas[ 1 ]-ExchangeRate
             document_header_text        = '' "A ser definido
             payment_terms               = lt_PurchaseOrderItemsDatas[ 1 ]-PaymentTerms
             unplanned_delivery_cost_ta  = lt_PurchaseOrderItemsDatas[ 1 ]-TaxCode
             unplnd_deliv_cost_tax_juri  = lt_PurchaseOrderItemsDatas[ 1 ]-Companycode
             to_br_supplier_invoice_nfd  = VALUE #(
                                             br_nfauthentication_date    = lcl_tools=>convert_abap_timestamp_2_epoch( iv_date = lv_dhRecbto_date )
                                             br_nfauthentication_time    = |PT{ lv_dhRecbto_time(2) }H{ lv_dhRecbto_time+2(2) }M{ lv_dhRecbto_time+4(2) }S|
                                             br_nfauthzn_protocol_numbe  = ls_protocolo-nProt
                                             br_nfauthzn_protocol_num_2  = ls_protocolo-nProt
                                             br_nfe_random_number        = is_header-ChaveNFe+34(9)
                                             br_nftype                   = 'YA'
                                             br_nota_fiscal              = is_header-NumeroNFe
             )
             to_suplr_invc_item_pur_ord = VALUE #( FOR item IN lt_PurchaseOrderItemsDatas INDEX INTO idx (
                                                     supplier_invoice_item       = idx
                                                     purchase_order              = item-PurchaseOrder
                                                     purchase_order_item         = item-PurchaseOrderItem
                                                     reference_document          = item-PurchasingHistoryDocument
                                                     reference_document_fiscal   = item-PurchasingHistoryDocumentYear
                                                     reference_document_item     = item-PurchasingHistoryDocumentItem
                                                     tax_code                    = item-TaxCode
                                                     quantity_in_purchase_order  = item-Quantity
                                                     supplier_invoice_item_amou  = item-NetAmount
                                                     document_currency           = item-DocumentCurrency
                                                     "purchase_order_qty_unit_is  = item-PurchaseOrderQuantityUnit
                                                     purchase_order_qty_unit_sa  = item-PurchaseOrderQuantityUnit
             ) )
         ).

         CONDENSE ls_business_data-invoice_gross_amount NO-GAPS.
         CONDENSE ls_business_data-direct_quoted_exchange_rat NO-GAPS.
         LOOP AT ls_business_data-to_suplr_invc_item_pur_ord ASSIGNING FIELD-SYMBOL(<f_items>).
           CONDENSE <f_items>-quantity_in_purchase_order NO-GAPS.
           CONDENSE <f_items>-supplier_invoice_item_amou NO-GAPS.
         ENDLOOP.

         DATA(lv_response) = lcl_api_hub_read=>post_supplier_invoice( ls_business_data ).

         IF lv_response-code NE 201.
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %action-etapa_800 = if_abap_behv=>mk-on ) ).
         ENDIF.

         lcl_api_hub_read=>get_messages( IMPORTING t_message = DATA(lt_message) ).

         LOOP AT lt_message INTO DATA(ls_message).
           APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                           %msg = ls_message-msg ) TO reported-_nfemonitorh.
         ENDLOOP.

       CATCH cx_http_dest_provider_error cx_web_http_client_error /iwbep/cx_cp_remote /iwbep/cx_gateway INTO DATA(lx_ERROR).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_800 = if_abap_behv=>mk-on ) ).
         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                         text = lx_ERROR->get_text( ) ) ) ).
     ENDTRY.
   ENDMETHOD.