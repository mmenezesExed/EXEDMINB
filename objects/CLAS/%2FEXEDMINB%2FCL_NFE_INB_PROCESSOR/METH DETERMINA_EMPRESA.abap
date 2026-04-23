   METHOD determina_empresa.
     "Valida Destinatario XML x Pedido
     "Valida Emissor // Busca ID do destinatario com base no CNPJ
     DATA(ls_destinatario) = lcl_api_hub_read=>read_supplier( taxnumber1 = CONV #( cs_header-Destinatario ) ).

     IF ls_destinatario-d-results IS INITIAL.
       failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = cs_header-ChaveNFe )
                                        %action-etapa_200 = if_abap_behv=>mk-on ) ).

       reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = cs_header-ChaveNFe )
                                          %msg = lcl_tools=>new_message(
                                                     number   = 006
                                                     severity = lcl_tools=>ms-error
                                                           v1 = lcl_tools=>format_cnpj( cs_header-Destinatario ) ) ) ).

       RETURN.
     ENDIF.

     READ TABLE ls_destinatario-d-results INDEX 1 INTO DATA(ls_supplier).

     ls_supplier-supplier = |{ ls_supplier-supplier WIDTH = 10 ALIGN = RIGHT PAD = '0' }|.

     SELECT SINGLE companycode
       FROM I_SupplierCompany
       WHERE Supplier EQ @ls_supplier-supplier
       INTO @cs_header-Empresa.

     IF sy-subrc NE 0.
       failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = cs_header-ChaveNFe )
                                        %action-etapa_200 = if_abap_behv=>mk-on ) ).

       reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = cs_header-ChaveNFe )
                                          %msg = lcl_tools=>new_message(
                                                     number   = 003
                                                     severity = lcl_tools=>ms-error
                                                           v1 = lcl_tools=>format_cnpj( cs_header-Destinatario ) ) ) ).

       RETURN.
     ENDIF.

     cs_header-LocalDeNegocio = cs_header-Destinatario+8(4).

   ENDMETHOD.