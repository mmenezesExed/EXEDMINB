   METHOD atualizar_qtd_delivery.

     LOOP AT it_delivery INTO DATA(ls_delivery).


       DATA:
         ls_business_data TYPE /exedminb/sc_api_delivery=>tys_a_inb_delivery_item_type,
         ls_entity_key    TYPE /exedminb/sc_api_delivery=>tys_a_inb_delivery_item_type,
         lo_http_client   TYPE REF TO if_web_http_client,
         lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
         lo_resource      TYPE REF TO /iwbep/if_cp_resource_entity,
         lo_request       TYPE REF TO /iwbep/if_cp_request_update,
         lo_response      TYPE REF TO /iwbep/if_cp_response_update.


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


           " Set entity key
           ls_entity_key = VALUE #(
                     delivery_document       = ls_delivery-Delivery
                     delivery_document_item  = ls_delivery-DeliveryDocumentItem ).

           " Prepare the business data
           ls_business_data = VALUE #(
                     actual_delivery_quantity    = ls_delivery-ActualDeliveryQuantity ).

           " Navigate to the resource and create a request for the update operation
           lo_resource = lo_client_proxy->create_resource_for_entity_set( 'A_INB_DELIVERY_ITEM' )->navigate_with_key( ls_entity_key ).

           DATA(lo_read_request) = lo_resource->create_request_for_read( ).
           DATA(lo_read_response) = lo_read_request->execute( ).
           DATA(lv_etag) = lo_read_response->get_etag( ).

           lo_request = lo_resource->create_request_for_update( /iwbep/if_cp_request_update=>gcs_update_semantic-patch ).

           " ETag is needed
           lo_request->set_if_match( lv_etag ).
           lo_request->set_business_data( EXPORTING is_business_data     = ls_business_data
                                                    it_provided_property = VALUE #( ( |ACTUAL_DELIVERY_QUANTITY| ) ) ).

           " Execute the request and retrieve the business data
           lo_response = lo_request->execute( ).

         CATCH cx_http_dest_provider_error cx_web_http_client_error INTO DATA(lx_http_error).
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                            %action-etapa_400 = if_abap_behv=>mk-on ) ).

           APPEND VALUE #( %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                             %msg = lcl_tools=>new_message(
                                                        number   = 993
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

         CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_error).
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                            %action-etapa_400 = if_abap_behv=>mk-on ) ).

           APPEND VALUE #( %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                             %msg = lcl_tools=>new_message(
                                                        number   = 993
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

           DATA(body) = lx_remote_error->http_error_body.
           lcl_tools=>extracs_json_messages( EXPORTING json        = body
                                             IMPORTING et_messages = DATA(ls_reported) ).

           APPEND LINES OF ls_reported-_nfemonitorh TO reported-_nfemonitorh.


         CATCH /iwbep/cx_gateway INTO DATA(lx_error).
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                            %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                            %action-etapa_400 = if_abap_behv=>mk-on ) ).

           APPEND VALUE #( %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                             %msg = lcl_tools=>new_message(
                                                        number   = 993
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.


           APPEND VALUE #( %key = VALUE #( chavenfe = ls_delivery-ChaveNFe )
                                             %msg = lcl_tools=>new_message(
                                                        number   = 900
                                                        severity = lcl_tools=>ms-information
                                                        v1 = lx_error->get_longtext( ) ) ) TO reported-_nfemonitorh.


       ENDTRY.
     ENDLOOP.

   ENDMETHOD.