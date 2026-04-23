   METHOD eliminar_item.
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

     READ ENTITIES OF /exedminb/i_nfemonitorh
       IN LOCAL MODE
       ENTITY _nfemonitori
       ALL FIELDS
       WITH VALUE #( ( ChaveNFe = ls_nfe_item_data-ChaveNFe
                       ItemNFe = ls_nfe_item_data-ItemNFe ) )
       RESULT DATA(lt_nfe_all_itens).

     "Se n encontrou, ou tem apenas 1, tem algo errado com a chave
     IF lines( lt_nfe_all_itens ) BETWEEN 0 AND 1.
       "Raise Error
       EXIT.

       "Se possui 2 linhas, exclui as  duas para na busca pegar a original da NFe
     ELSEIF lines( lt_nfe_all_itens ) EQ 2.
       MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         DELETE FROM CORRESPONDING #( lt_nfe_all_itens ).

       "Se possuir mais de 2, exclui a selecionada e redistribui a qtd para o primeiro item
     ELSE.
       MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         DELETE FROM VALUE #( ( CORRESPONDING #( ls_nfe_item_data ) ) ).

       "Se excluiu a primeira linha, ditribui na segunda
       IF line_exists( lt_nfe_all_itens[ ItemIdDiv = COND #( WHEN ls_nfe_item_data-ItemIdDiv = 10 THEN 20 ELSE 10 ) ] ).
         DATA(ls_item_div_to_chg) = lt_nfe_all_itens[ ItemIdDiv = COND #( WHEN ls_nfe_item_data-ItemIdDiv = 10 THEN 20 ELSE 10 ) ].
       ELSE.
         "Raise Error
         EXIT.
       ENDIF.

       MODIFY ENTITY IN LOCAL MODE /exedminb/i_nfemonitori
         UPDATE FROM VALUE #( (  ChaveNFe = ls_item_div_to_chg-ChaveNFe
                                  ItemNFe = ls_item_div_to_chg-ItemNFe
                                ItemIdDiv = ls_item_div_to_chg-ItemIdDiv
                               Quantidade = ls_item_div_to_chg-Quantidade + ls_nfe_item_data-Quantidade
                                Valoricms = ls_item_div_to_chg-Valoricms + ls_nfe_item_data-Valoricms
                                     Lote = ls_item_div_to_chg-Lote
                                 %control = VALUE #( Quantidade = if_abap_behv=>mk-on
                                                     Lote = if_abap_behv=>mk-on
                                                     Valoricms = if_abap_behv=>mk-on ) ) ).

     ENDIF.

   ENDMETHOD.