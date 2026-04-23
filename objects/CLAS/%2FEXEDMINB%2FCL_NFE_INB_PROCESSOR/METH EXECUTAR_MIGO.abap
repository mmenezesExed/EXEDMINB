   METHOD executar_migo.
     TYPES: BEGIN OF y_Material_Document_Item,
              goods_movement_type    TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-goods_movement_type,
              material               TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-material,
              plant                  TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-plant,
              storage_location       TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-storage_location,
              supplier               TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-supplier,
              purchase_order         TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-purchase_order,
              purchase_order_item    TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-purchase_order_item,
              quantity_in_base_unit  TYPE string,
              "shelf_life_expiration_date  = '20170101'
              "manufacture_date            = '20170101'
              material_document_line TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_item_t-material_document_line,
            END OF y_Material_Document_Item.

     TYPES tt_Material_Document_Item TYPE TABLE OF y_Material_Document_Item WITH EMPTY KEY.

     TYPES: BEGIN OF y_bisiness_data,
              document_date             TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_head_2-document_date,
              posting_date              TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_head_2-posting_date,
              reference_document        TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_head_2-reference_document,
              goods_movement_code       TYPE /exedminb/cl_api_material_doc=>tys_a_material_document_head_2-goods_movement_code,
              to_Material_Document_Item TYPE tt_Material_Document_Item,
            END OF y_bisiness_data.


     DATA:
       ls_business_data        TYPE y_bisiness_data,
       ls_business_data_result TYPE y_bisiness_data,
       lo_http_client          TYPE REF TO if_web_http_client,
       lo_client_proxy         TYPE REF TO /iwbep/if_cp_client_proxy,
       lo_request              TYPE REF TO /iwbep/if_cp_request_create,
       lo_response             TYPE REF TO /iwbep/if_cp_response_create.


     TRY.
         cl_abap_tstmp=>systemtstmp_utc2syst(
           EXPORTING
             utc_tstmp = cl_abap_tstmp=>utclong2tstmp_short( is_header-DataEmissao )
           IMPORTING
             syst_date = DATA(lv_document_date)
             syst_time = DATA(lv_document_time)
         ).

         SELECT FROM I_PurchaseOrderItemAPI01
           FIELDS PurchaseOrder,
                  PurchaseOrderItem,
                  material,
                  plant,
                  StorageLocation,
                  SupplierMaterialNumber
           FOR ALL ENTRIES IN @it_items
           WHERE PurchaseOrder = @it_items-Pedido
             AND PurchaseOrderItem = @it_items-ItemPedido
           INTO TABLE @DATA(lt_PurchaseOrderItemsDatas).


*       Prepare business data
         ls_business_data = VALUE #(
           document_date               = lcl_tools=>convert_abap_timestamp_2_epoch( iv_date = lv_document_date )
           posting_date                = lcl_tools=>convert_abap_timestamp_2_epoch( iv_date = cl_abap_context_info=>get_system_date( ) )
           reference_document          = |{ is_header-NumeroNFe }{ is_header-Serie }|
           goods_movement_code         = '01'
           to_Material_Document_Item     = VALUE #( FOR item IN it_items INDEX INTO idx (
              goods_movement_type         = '101'
              material                    = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-Material )
              plant                       = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-Plant )
              storage_location            = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-StorageLocation )
              supplier                    = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-SupplierMaterialNumber )
              purchase_order              = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-PurchaseOrder )
              purchase_order_item         = COND #( WHEN line_exists( lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                  PurchaseOrderItem = item-ItemPedido ] ) THEN lt_PurchaseOrderItemsDatas[ PurchaseOrder = item-Pedido
                                                                                                                                                                           PurchaseOrderItem = item-ItemPedido ]-PurchaseOrderItem )
              quantity_in_base_unit       = '0'
              "shelf_life_expiration_date  = '20170101'
              "manufacture_date            = '20170101'
              material_document_line      = idx ) ) ).



         DATA(lv_response) = lcl_api_hub_read=>post_material_doc( ls_business_data ).

         IF lv_response-code NE 200.
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %action-etapa_700 = if_abap_behv=>mk-on ) ).
         ENDIF.

         lcl_api_hub_read=>get_messages( IMPORTING t_message = DATA(lt_message) ).

         LOOP AT lt_message INTO DATA(ls_message).
           APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                           %msg = ls_message-msg ) TO reported-_nfemonitorh.
         ENDLOOP.

       CATCH cx_http_dest_provider_error cx_web_http_client_error /iwbep/cx_cp_remote /iwbep/cx_gateway INTO DATA(lx_ERROR).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_700 = if_abap_behv=>mk-on ) ).
         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                         text = lx_ERROR->get_text( ) ) ) ).

     ENDTRY.
   ENDMETHOD.