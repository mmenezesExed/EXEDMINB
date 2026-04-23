   METHOD cria_delivery.
     TYPES:
       BEGIN OF ty_deep.
         INCLUDE TYPE /exedminb/sc_api_delivery=>tys_a_inb_delivery_header_type.
     TYPES:
         to_delivery_document_item TYPE /exedminb/sc_api_delivery=>tyt_a_inb_delivery_item_type,
       END OF ty_deep.

     DATA:
       ls_business_data TYPE ty_deep,
       lo_http_client   TYPE REF TO if_web_http_client,
       lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
       lo_request       TYPE REF TO /iwbep/if_cp_request_create,
       lo_response      TYPE REF TO /iwbep/if_cp_response_create.


     TRY.
         " Create http client
         DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement( comm_scenario = '/EXEDMINB/SCN_API_DELIVERY' ).
         lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

*        " Create http client
         lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
           EXPORTING
              is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                  proxy_model_id      = '/EXEDMINB/SC_API_DELIVERY'
                                                  proxy_model_version = '0001' )
             io_http_client             = lo_http_client
             iv_relative_service_root   = '' ).

         ASSERT lo_http_client IS BOUND.


*        Prepare business data
         ls_business_data = VALUE #(
             delivery_document = ''
             delivery_document_by_suppl = is_header-NumeroNFe
             to_delivery_document_item = VALUE #( FOR line IN it_items ( delivery_document = '' reference_sddocument = line-Pedido reference_sddocument_item = line-ItemPedido ) )
         ).

         " Navigate to the resource and create a request for the create operation
         lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_INB_DELIVERY_HEADER' )->create_request_for_create( ).

         " Return a data description node for the deep inboud delivery
         DATA(lo_data_desc_node_so) = lo_request->create_data_descripton_node( ).
*        Set the properties of the Header node
         lo_data_desc_node_so->set_properties( VALUE #( ( |DELIVERY_DOCUMENT| )
                                                        ( |DELIVERY_DOCUMENT_BY_SUPPL| )  )  ).

         " Add a child node Item for a navigation property
         DATA(lo_data_desc_node_so_item) = lo_data_desc_node_so->add_child( 'TO_DELIVERY_DOCUMENT_ITEM' ).
         " Set the properties of the Item node
         lo_data_desc_node_so_item->set_properties( VALUE #( ( |DELIVERY_DOCUMENT| )
                                                             ( |REFERENCE_SDDOCUMENT| )
                                                             ( |REFERENCE_SDDOCUMENT_ITEM| ) ) ).

         lo_request->set_deep_business_data( is_business_data    = ls_business_data
                                             io_data_description = lo_data_desc_node_so ).

         " Execute the request
         lo_response = lo_request->execute( ).

         " Get the after image
         lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).
         delivery = ls_business_data-delivery_document.

       CATCH cx_http_dest_provider_error cx_web_http_client_error INTO DATA(lx_http_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_400 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                           %msg = lcl_tools=>new_message(
                                                      number   = 995
                                                      severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

       CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_400 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                           %msg = lcl_tools=>new_message(
                                                      number   = 995
                                                      severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

         DATA(body) = lx_remote_error->http_error_body.
         lcl_tools=>extracs_json_messages( EXPORTING json        = body
                                           IMPORTING et_messages = DATA(ls_reported) ).

         APPEND LINES OF ls_reported-_nfemonitorh TO reported-_nfemonitorh.


       CATCH /iwbep/cx_gateway INTO DATA(lx_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_400 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                           %msg = lcl_tools=>new_message(
                                                      number   = 995
                                                      severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.


         APPEND VALUE #( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                           %msg = lcl_tools=>new_message(
                                                      number   = 900
                                                      severity = lcl_tools=>ms-information
                                                      v1 = lx_error->get_longtext( ) ) ) TO reported-_nfemonitorh.

     ENDTRY.
   ENDMETHOD.