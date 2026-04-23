   METHOD dividir_item.
     IF it_keys IS INITIAL.
       "Raise Error
       EXIT.
     ENDIF.

     READ ENTITIES OF /exedminb/i_nfemonitorh
       IN LOCAL MODE
       ENTITY _nfemonitori
       ALL FIELDS
       WITH VALUE #( ( %tky = it_keys[ 1 ]-%tky ) )
       RESULT DATA(lt_nfe_item_data).

     IF lt_nfe_item_data IS INITIAL.
       "Raise Error
       EXIT.
     ENDIF.

     DATA(ls_nfe_item_data) = lt_nfe_item_data[ 1 ].



     IF it_keys[ 1 ]-%param-qCom = 0.
       failed-_nfemonitori = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                        %action-dividir = if_abap_behv=>mk-on ) ).
       reported-_nfemonitori = VALUE #( ( %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                          %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                text = 'Quantidade não pode ser 0!' ) ) ).
       EXIT.

     ELSEIF ls_nfe_item_data-Quantidade - it_keys[ 1 ]-%param-qCom <= 0.
       failed-_nfemonitori = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                        %action-dividir = if_abap_behv=>mk-on ) ).
       reported-_nfemonitori = VALUE #( ( %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                          %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                text = 'Quant. do item inferior a quant. pretendida!' ) ) ).
       EXIT.
     ENDIF.



     IF it_keys[ 1 ]-%param-ValorICMS = 0.
       failed-_nfemonitori = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                        %action-dividir = if_abap_behv=>mk-on ) ).
       reported-_nfemonitori = VALUE #( ( %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                          %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                text = 'Valor ICMS não pode ser 0!' ) ) ).
       EXIT.

     ELSEIF ls_nfe_item_data-ValorICMS - it_keys[ 1 ]-%param-ValorICMS <= 0.
       failed-_nfemonitori = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                        %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                        %action-dividir = if_abap_behv=>mk-on ) ).
       reported-_nfemonitori = VALUE #( ( %key = VALUE #( chavenfe = ls_nfe_item_data-ChaveNFe )
                                          %msg = lcl_tools=>new_message_with_text( severity = lcl_tools=>ms-error
                                                                                text = 'Valor ICMS inferior ao valor pretendido!' ) ) ).
       EXIT.
     ENDIF.

     SELECT MAX( ItemIdDiv ) FROM /exedminb/t_nfeitemdiv
       WHERE Id EQ @ls_nfe_item_data-ChaveNFe
         AND ItemId EQ @ls_nfe_item_data-ItemNFe
       INTO @DATA(lv_maxItemIdDiv).


     IF ls_nfe_item_data-ItemIdDiv IS INITIAL.
       "Primeira divisão? Cria linha inicial
       lv_maxItemIdDiv += 10.

       MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         CREATE FROM VALUE #( (  %cid = 'DIVIDIR'
                                 ChaveNFe = ls_nfe_item_data-ChaveNFe
                                 ItemNFe = ls_nfe_item_data-ItemNFe
                               ItemIdDiv = lv_maxItemIdDiv
                              Quantidade = ls_nfe_item_data-Quantidade - it_keys[ 1 ]-%param-qCom
                              ValorICMS  = ls_nfe_item_data-ValorICMS - it_keys[ 1 ]-%param-ValorICMS
                                    Lote = ls_nfe_item_data-Lote
                                  Pedido = ls_nfe_item_data-Pedido
                              ItemPedido = ls_nfe_item_data-ItemPedido ) ).

     ELSE.
       "Já foi dividido? Edita quantidade da linha referencia
       MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         UPDATE FROM VALUE #( (  ChaveNFe = ls_nfe_item_data-ChaveNFe
                                  ItemNFe = ls_nfe_item_data-ItemNFe
                                ItemIdDiv = ls_nfe_item_data-ItemIdDiv
                               Quantidade = ls_nfe_item_data-Quantidade - it_keys[ 1 ]-%param-qCom
                                ValorICMS = ls_nfe_item_data-ValorICMS - it_keys[ 1 ]-%param-ValorICMS
                                     Lote = ls_nfe_item_data-Lote
                                 %control = VALUE #( Quantidade = if_abap_behv=>mk-on
                                                     Lote = if_abap_behv=>mk-on
                                                     ValorICMS = if_abap_behv=>mk-on ) ) ).

     ENDIF.

     "Cria linha nova
     lv_maxItemIdDiv += 10.

     MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         CREATE FROM VALUE #( ( %cid = 'DIVIDIR'
                                ChaveNFe = ls_nfe_item_data-ChaveNFe
                                 ItemNFe = ls_nfe_item_data-ItemNFe
                               ItemIdDiv = lv_maxItemIdDiv
                              Quantidade = it_keys[ 1 ]-%param-qCom
                               ValorICMS = it_keys[ 1 ]-%param-ValorICMS
                                    Lote = it_keys[ 1 ]-%param-Lote ) ).
   ENDMETHOD.