   METHOD simula_impostos.

     DATA: lv_json_req    TYPE string,
           lv_json_resp   TYPE string,
           lv_status_code TYPE i,
           lv_uuid        TYPE sysuuid_c32,
           lv_lines_block TYPE string,
           lv_cfop        TYPE string.

     TRY.
         lv_uuid = cl_system_uuid=>create_uuid_c32_static( ).
       CATCH cx_uuid_error.
         lv_uuid = |{ sy-datum }{ sy-uzeit }|.
     ENDTRY.

     " Dados fiscais do emitente
     SELECT SINGLE cnpj, ie, crt
       FROM /exedminb/t_nfeissuer
       WHERE Id = @is_header-ChaveNFe
       INTO @DATA(ls_issuer).

     " Endereço do emitente
     SELECT SINGLE xLgr, nro, xMun, uf, cep
       FROM /exedminb/t_nfeissueraddr
       WHERE Id = @is_header-ChaveNFe
       INTO @DATA(ls_issuer_addr).

     " Dados fiscais do destinatário
     " indIEDest: 1=Contribuinte ICMS | 2=Isento | 9=Não Contribuinte
     SELECT SINGLE cnpj_cpf, ie, indIEDest
       FROM /exedminb/t_nferecipient
       WHERE Id = @is_header-ChaveNFe
       INTO @DATA(ls_recipient).

     " Endereço do destinatário
     SELECT SINGLE xLgr, nro, xMun, uf, cep
       FROM /exedminb/t_nferecipaddr
       WHERE Id = @is_header-ChaveNFe
       INTO @DATA(ls_recipient_addr).

     " CFOP da operação
     DATA(ls_first_item) = it_items[ 1 ].
     lv_cfop = ls_first_item-cfop.

     " Data de emissão no formato UTC (DataEmissao = YYYYMMDDHHMMSS)
     DATA(lv_date_raw) = CONV string( is_header-DataEmissao ).
     DATA(lv_date_utc) =
       lv_date_raw(4)    && |-| &&
       lv_date_raw+4(2)  && |-| &&
       lv_date_raw+6(2)  && |T| &&
       lv_date_raw+8(2)  && |:| &&
       lv_date_raw+10(2) && |:| &&
       lv_date_raw+12(2) && |Z|.

     LOOP AT it_items INTO DATA(ls_item).

       DATA(lv_qty_str)   = |{ ls_item-Quantidade   DECIMALS = 3 }|.
       DATA(lv_price_str) = |{ ls_item-ValorUnitario DECIMALS = 2 }|.

       " NCM vem direto do XML da NF-e via I_NFeMonitorI
       DATA(lv_ncm_class) =
         |\{"itemStandardClassificationSystemCode":"ncm",|
         && |"itemStandardClassificationCode":"| && ls_item-ncm && |"\}|.

       " Origem do material: campo Origem da view
       DATA(lv_add_info) =
         |\{"type":"materialOrigin","information":"| && ls_item-Origem && |"\}|.

       DATA(lv_line) =
         |\{|
         && |"id":| && ls_item-ItemNFe && |,|
         && |"itemCode":"| && condense( ls_item-Material ) && |",|
         && |"itemType":"M",|
         && |"quantity":| && lv_qty_str && |,|
         && |"unitPrice":| && lv_price_str && |,|
         && |"itemClassifications":[| && lv_ncm_class && |],|
         && |"additionalItemInformation":[| && lv_add_info && |]|
         && |\}|.

       lv_lines_block = COND #(
         WHEN lv_lines_block IS INITIAL THEN lv_line
         ELSE lv_lines_block && |,| && lv_line ).

     ENDLOOP.

     DATA(lv_loc_block) =
       |\{"type":"SHIP_FROM",|
       && |"addressLine1":"| && condense( ls_issuer_addr-xLgr ) && | | && condense( ls_issuer_addr-nro ) && |",|
       && |"zipCode":"| && ls_issuer_addr-cep && |",|
       && |"city":"| && condense( ls_issuer_addr-xMun ) && |",|
       && |"state":"| && ls_issuer_addr-uf && |",|
       && |"country":"BR"\},|
       && |\{"type":"SHIP_TO",|
       && |"addressLine1":"| && condense( ls_recipient_addr-xLgr ) && | | && condense( ls_recipient_addr-nro ) && |",|
       && |"zipCode":"| && ls_recipient_addr-cep && |",|
       && |"city":"| && condense( ls_recipient_addr-xMun ) && |",|
       && |"state":"| && ls_recipient_addr-uf && |",|
       && |"country":"BR"\}|.

     " CRT: 1=Simples Nacional | 2=Simples Excesso | 3=Regime Normal
     " IE do destinatário: enviada apenas quando indIEDest = '1' (contribuinte ICMS)
     DATA(lv_party_block) =
       |\{"id":"1","role":"SHIP_FROM","taxRegistration":[|
       && |\{"type":"CNPJ","number":"| && is_header-Emitente && |"\},|
       && |\{"type":"IE","number":"| && ls_issuer-ie && |"\},|
       && |\{"type":"taxRegimenCode","number":"| && ls_issuer-crt && |"\}|
       && |]\},|
       && |\{"id":"2","role":"SHIP_TO","taxRegistration":[|
       && |\{"type":"CNPJ","number":"| && is_header-Destinatario && |"\}|
       && COND string( WHEN ls_recipient-indIEDest = '1'
                       THEN |,\{"type":"IE","number":"| && ls_recipient-ie && |"\}| )
       && |]\}|.

     lv_json_req =
       |\{|
       && |"id":"| && lv_uuid && |",|
       && |"companyId":"| && is_header-Empresa && |",|
       && |"date":"| && lv_date_utc && |",|
       && |"saleorPurchase":"p",|
       && |"operationNatureCode":"| && lv_cfop && |",|
       && |"grossOrNet":"n",|
       && |"currency":"BRL",|
       && |"lines":[| && lv_lines_block && |],|
       && |"locations":[| && lv_loc_block && |],|
       && |"parties":[| && lv_party_block && |]|
       && |\}|.

     " Chamada HTTP ao Avalara
*     TRY.
**         DATA(lo_dest) = cl_http_destination_provider=>create_by_comm_arrangement(
**           comm_scenario  = '/EXEDMINB/AVALARA_COMM'
**           service_id     = '/EXEDMINB/AVALARA_CALC_SRV'
**           comm_system_id = is_header-Empresa
**         ).
*
*         DATA(lo_http) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
*         DATA(lo_req)  = lo_http->get_http_request( ).
*         lo_req->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
*         lo_req->set_header_field( i_name = 'Accept'       i_value = 'application/json' ).
*         lo_req->set_text( lv_json_req ).
*
*         DATA(lo_resp)  = lo_http->execute( if_web_http_client=>post ).
*         lv_status_code = lo_resp->get_status( )-code.
*         lv_json_resp   = lo_resp->get_text( ).
*         lo_http->close( ).
*
*       CATCH cx_http_dest_provider_error INTO DATA(lx_dest).
*         INSERT VALUE #( %tky        = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                         %fail-cause = if_abap_behv=>cause-unspecific )
*                INTO TABLE failed-_nfemonitorh.
*         INSERT VALUE #( %tky = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                         %msg = new_message_with_text(
*                                  severity = if_abap_behv_message=>severity-error
*                                  text     = |Erro destino Avalara: | && lx_dest->get_text( ) ) )
*                INTO TABLE reported-_nfemonitorh.
*         RETURN.
*
*       CATCH cx_web_http_client_error INTO DATA(lx_http).
*         INSERT VALUE #( %tky        = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                         %fail-cause = if_abap_behv=>cause-unspecific )
*                INTO TABLE failed-_nfemonitorh.
*         INSERT VALUE #( %tky = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                         %msg = new_message_with_text(
*                                  severity = if_abap_behv_message=>severity-error
*                                  text     = |Erro HTTP Avalara: | && lx_http->get_text( ) ) )
*                INTO TABLE reported-_nfemonitorh.
*         RETURN.
*     ENDTRY.

     " Verificar HTTP status
*     IF lv_status_code <> 200 AND lv_status_code <> 201.
*       INSERT VALUE #( %tky        = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                       %fail-cause = if_abap_behv=>cause-unspecific )
*              INTO TABLE failed-_nfemonitorh.
*       INSERT VALUE #( %tky = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-error
*                                text     = |Avalara HTTP | && lv_status_code
*                                           && | - | && lv_json_resp(200) ) )
*              INTO TABLE reported-_nfemonitorh.
*       RETURN.
*     ENDIF.

     " Comparação dos impostos NF-e x Avalara
     " ICMS e IPI : campos ValorICMS / ValorIPI direto de I_NFeMonitorI
     " PIS e COFINS: lidos de t_nfetaxpis / t_nfetaxcofins por ChaveNFe + ItemNFe
     DATA(lv_tol) = CONV wrbtr( '0.01' ).

     LOOP AT it_items INTO ls_item.

       SELECT SINGLE vPIS
         FROM /exedminb/t_nfetaxpis
         WHERE Id     = @is_header-ChaveNFe
           AND ItemId = @ls_item-ItemNFe
         INTO @DATA(lv_pis_nfe).

       SELECT SINGLE vCOFINS
         FROM /exedminb/t_nfetaxcofins
         WHERE Id     = @is_header-ChaveNFe
           AND ItemId = @ls_item-ItemNFe
         INTO @DATA(lv_cofins_nfe).

       DATA(lv_icms_aval)   = get_tax_from_response( iv_json    = lv_json_resp
                                                      iv_lineid  = ls_item-ItemNFe
                                                      iv_taxtype = 'ICMS'   ).
       DATA(lv_ipi_aval)    = get_tax_from_response( iv_json    = lv_json_resp
                                                      iv_lineid  = ls_item-ItemNFe
                                                      iv_taxtype = 'IPI'    ).
       DATA(lv_pis_aval)    = get_tax_from_response( iv_json    = lv_json_resp
                                                      iv_lineid  = ls_item-ItemNFe
                                                      iv_taxtype = 'PIS'    ).
       DATA(lv_cofins_aval) = get_tax_from_response( iv_json    = lv_json_resp
                                                      iv_lineid  = ls_item-ItemNFe
                                                      iv_taxtype = 'COFINS' ).

       IF   abs( ls_item-ValorICMS - lv_icms_aval   ) > lv_tol
         OR abs( ls_item-ValorIPI  - lv_ipi_aval    ) > lv_tol
         OR abs( lv_pis_nfe        - lv_pis_aval    ) > lv_tol
         OR abs( lv_cofins_nfe     - lv_cofins_aval ) > lv_tol.

*         INSERT VALUE #(
*           %tky = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
*           %msg = new_message_with_text(
*                    severity = if_abap_behv_message=>severity-error
*                    text = |Item | && ls_item-ItemNFe && | - Divergência: |
*                           && |ICMS(NF=|   && ls_item-ValorICMS  && |/Aval=| && lv_icms_aval   && |) |
*                           && |IPI(NF=|    && ls_item-ValorIPI   && |/Aval=| && lv_ipi_aval    && |) |
*                           && |PIS(NF=|    && lv_pis_nfe         && |/Aval=| && lv_pis_aval    && |) |
*                           && |COFINS(NF=| && lv_cofins_nfe      && |/Aval=| && lv_cofins_aval && |)| )
*         ) INTO TABLE reported-_nfemonitorh.

       ENDIF.
     ENDLOOP.

     IF reported-_nfemonitorh IS NOT INITIAL.
       INSERT VALUE #( %tky        = VALUE #( %key-ChaveNFe = is_header-ChaveNFe )
                       %fail-cause = if_abap_behv=>cause-unspecific )
              INTO TABLE failed-_nfemonitorh.
     ENDIF.

   ENDMETHOD.