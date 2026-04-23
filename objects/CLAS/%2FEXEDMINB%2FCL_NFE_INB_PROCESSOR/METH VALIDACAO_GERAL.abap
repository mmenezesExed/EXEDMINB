   METHOD validacao_geral.
     "Validações Header

     "Valida Fornecedor XML x Pedido // Busca ID do emissor com base no CNPJ
     DATA(ls_emissor) = lcl_api_hub_read=>read_supplier( taxnumber1 = CONV #( is_header-Emitente ) ).

     IF ls_emissor-d-results IS INITIAL.
       failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                        %action-etapa_200 = if_abap_behv=>mk-on ) ).

       reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %msg = lcl_tools=>new_message(
                                                     number   = 005
                                                     severity = lcl_tools=>ms-error
                                                           v1 = lcl_tools=>format_cnpj( is_header-Emitente ) ) ) ).

       RETURN.
     ENDIF.

     READ TABLE ls_emissor-d-results INDEX 1 INTO DATA(ls_supplier).

     ls_supplier-supplier = |{ ls_supplier-supplier WIDTH = 10 ALIGN = RIGHT PAD = '0' }|.

     "Verifica se Emitente não bloqueados
     IF ls_supplier-businesspartnerisblocked NE abap_false.
       failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                      %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                      %action-etapa_200 = if_abap_behv=>mk-on ) ).

       reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %msg = lcl_tools=>new_message(
                                                     number   = 007
                                                     severity = lcl_tools=>ms-error
                                                           v1 = lcl_tools=>format_cnpj( is_header-Emitente ) ) ) ).

       RETURN.
     ENDIF.

     SELECT * FROM /exedminb/i_ped_abertos AS _PedAbertos
             WHERE _Pedabertos~Supplier EQ @ls_supplier-supplier
               AND _Pedabertos~QtdEmAberto > 0
             INTO TABLE @DATA(lt_pedidosabertos).

     IF lt_pedidosabertos IS INITIAL.
       failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                        %action-etapa_200 = if_abap_behv=>mk-on ) ).

       reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %msg = lcl_tools=>new_message(
                                                     number   = 008
                                                     severity = lcl_tools=>ms-error
                                                           v1 = lcl_tools=>format_cnpj( is_header-Emitente ) ) ) ).

       RETURN.
     ENDIF.


     "Validações Itens
     LOOP AT it_items INTO DATA(ls_items) WHERE Pedido IS NOT INITIAL
                                            AND ItemPedido IS NOT INITIAL.

       "Busca dados pedido/item
       SELECT SINGLE FROM I_PurchaseOrderAPI01      AS _po
               INNER JOIN I_PurchaseOrderItemAPI01  AS _POItem ON _po~PurchaseOrder = _POItem~PurchaseOrder
               INNER JOIN /exedminb/i_ped_abertos   AS _POIAberto ON _POItem~PurchaseOrder = _POIAberto~Pedido
                                                                 AND _POItem~PurchaseOrderItem = _POIAberto~ItemPedido
          LEFT OUTER JOIN I_Plant                   AS _Centro ON _Centro~Plant = _POItem~Plant

          LEFT OUTER JOIN I_ProductValuationBasic   AS _pvb    ON _pvb~Product = _POItem~Material
                                                              AND _pvb~ValuationArea = _POItem~Plant

        FIELDS _po~PurchaseOrder, _POItem~PurchaseOrderItem, _po~PurchasingProcessingStatus, _pvb~ProductOriginType, _po~CompanyCode, _Centro~BusinessPlace,
               _po~PurchasingDocumentDeletionCode, _po~Supplier, _po~Customer, _POItem~Material, _POItem~Plant, _POIAberto~QtdConsumida, _POIAberto~QtdEmAberto,
               _POItem~br_ncm

       WHERE _po~PurchaseOrder EQ @ls_items-Pedido
         AND _POItem~PurchaseOrderItem EQ @ls_items-ItemPedido
       INTO @DATA(ls_pedido).

       "Pedido existe?
       IF ls_pedido IS INITIAL.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 010
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido ) ) ).
       ENDIF.

       "Valida Fornecedor XML = Fornecedor Pedido
       IF ls_pedido-Supplier NE ls_supplier-supplier.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 009
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido ) ) ).

         CONTINUE.
       ENDIF.

       "Valida Local Negocio Destinatario X Centro Pedido
       IF ls_pedido-BusinessPlace NE is_header-LocalDeNegocio OR
          ls_pedido-CompanyCode NE is_header-Empresa.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 002
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido ) ) ).
         CONTINUE.
       ENDIF.

       "Validar se pedido liberado
       "Validar se pedido/item está eliminado/bloqueado
       IF ls_pedido-PurchasingDocumentDeletionCode NE abap_false.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 011
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido ) ) ).

         CONTINUE.
       ENDIF.

       IF ls_pedido-PurchasingProcessingStatus NE '05'.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 012
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido ) ) ).

         CONTINUE.
       ENDIF.

       "Possui material?
       IF ls_pedido-Material IS INITIAL.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 014
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido ) ) ).
       ENDIF.


       DATA(ls_product_plant) = lcl_api_hub_read=>read_product_plant( Product = CONV #( ls_pedido-Material )
                                                                      Plant   = CONV #( ls_pedido-Plant ) ).

       "Valida NCM
       ls_items-ncm = replace( val = ls_items-ncm sub = '.' with = '' occ = 0 ).
       IF ls_product_plant-d-results IS INITIAL.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 013
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_pedido-Material
                                                           v2 = ls_pedido-Plant ) ) ).

         CONTINUE.

       ELSEIF NOT line_exists( ls_product_plant-d-results[ ConsumptionTaxCtrlCode = ls_items-ncm ] ) and
                  ls_items-ncm ne ls_pedido-br_ncm.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 015
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido
                                                           v3 = ls_pedido-Material  ) ) ).

         CONTINUE.
       ENDIF.


       "Valida Origem
       IF ls_items-Origem NE ls_pedido-ProductOriginType.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 016
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido
                                                           v3 = ls_pedido-Material
                                                           v4 = ls_pedido-Plant   ) ) ).

         CONTINUE.
       ENDIF.


       "Validar saldo quantidade disponivel
       IF ls_pedido-QtdEmAberto LT ls_items-Quantidade.
         failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                          %action-etapa_200 = if_abap_behv=>mk-on ) ).

         reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = is_header-ChaveNFe )
                                            %msg = lcl_tools=>new_message(
                                                     number   = 017
                                                     severity = lcl_tools=>ms-error
                                                           v1 = ls_items-Pedido
                                                           v2 = ls_items-ItemPedido ) ) ).
         CONTINUE.
       ENDIF.
     ENDLOOP.

     "Se n apresentou erro nos itens com pedido item, verifica se há linhas
     "com pedido ou item vazio para status pendente açao usuario
     IF failed-_nfemonitorh IS INITIAL.
       LOOP AT it_items TRANSPORTING NO FIELDS WHERE Pedido IS INITIAL
                                                  OR ItemPedido IS INITIAL.
         itens_sem_pedido = abap_true.
         EXIT.
       ENDLOOP.

     ENDIF.
   ENDMETHOD.