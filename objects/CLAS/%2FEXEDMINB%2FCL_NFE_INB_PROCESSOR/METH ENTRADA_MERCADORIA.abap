   METHOD entrada_mercadoria.

     TYPES ty_return TYPE STANDARD TABLE OF /exedminb/sc_api_delivery=>tys_putaway_report.

     DATA:
       ls_entity_key        TYPE /exedminb/sc_api_delivery=>tys_a_inb_delivery_header_type,
       ls_parameter         TYPE /exedminb/sc_api_delivery=>tys_parameters_11,
       la_business_data     TYPE ty_return,
       lo_http_client       TYPE REF TO if_web_http_client,
       lo_client_proxy      TYPE REF TO /iwbep/if_cp_client_proxy,
       lo_function_request  TYPE REF TO /iwbep/if_cp_request_function,
       lo_function          TYPE REF TO /iwbep/if_cp_resource_function,
       lo_function_response TYPE REF TO /iwbep/if_cp_response_function.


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

         ls_entity_key = VALUE #(
                            delivery_document = iv_delivery ).

         DATA(lo_read_resource) = lo_client_proxy->create_resource_for_entity_set( 'A_INB_DELIVERY_HEADER' )->navigate_with_key( ls_entity_key ).
         DATA(lo_read_request) = lo_read_resource->create_request_for_read( ).
         DATA(lo_read_response) = lo_read_request->execute( ).
         DATA(lv_etag) = lo_read_response->get_etag( ).


*        Prepare parameter
         ls_parameter = VALUE #(
                   delivery_document           = iv_delivery
                   actual_goods_movement_date  = |{ cl_abap_context_info=>get_system_date( ) }{ cl_abap_context_info=>get_system_time( ) }| ).

         " Navigate to the resource and create a request for the create operation
         lo_function = lo_client_proxy->create_resource_for_function( 'POST_GOODS_RECEIPT' ).
         lo_function->set_parameter( is_parameter = ls_parameter ).
         lo_function_request = lo_function->create_request( ).
         lo_function_request->set_if_match( lv_etag ).

         " Execute the request
         lo_function_response = lo_function_request->execute( /iwbep/if_cp_request_function=>gcs_http_method-post ).

         " Get the after image
         lo_function_response->get_business_data( IMPORTING ea_response_data = la_business_data ).

       CATCH cx_http_dest_provider_error cx_web_http_client_error INTO DATA(lx_http_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %action-etapa_700 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %msg = lcl_tools=>new_message( number   = 990
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

       CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %action-etapa_700 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %msg = lcl_tools=>new_message( number   = 990
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.

         DATA(body) = lx_remote_error->http_error_body.
         lcl_tools=>extracs_json_messages( EXPORTING json        = body
                                           IMPORTING et_messages = DATA(ls_reported) ).

         APPEND LINES OF ls_reported-_nfemonitorh TO reported-_nfemonitorh.


       CATCH /iwbep/cx_gateway INTO DATA(lx_error).
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %action-etapa_700 = if_abap_behv=>mk-on ) ).

         APPEND VALUE #( %msg = lcl_tools=>new_message( number   = 990
                                                        severity = lcl_tools=>ms-information ) ) TO reported-_nfemonitorh.


         APPEND VALUE #( %msg = lcl_tools=>new_message( number   = 900
                                                        severity = lcl_tools=>ms-information
                                                        v1 = lx_error->get_longtext( ) ) ) TO reported-_nfemonitorh.

     ENDTRY.

   ENDMETHOD.