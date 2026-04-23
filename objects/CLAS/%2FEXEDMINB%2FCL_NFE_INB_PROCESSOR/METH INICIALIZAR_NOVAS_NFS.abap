   METHOD inicializar_novas_nfs.
     DATA: failed   TYPE yt_failed,
           reported TYPE yt_resported,
           mapped   TYPE yt_mapped.

     DATA lt_nfeitem TYPE tt_nfeitem.
     DATA lt_historico TYPE TABLE OF /exedminb/i_historico.

     lt_nfeitem = it_nfeitem.

     me->map_nfei_tables_to_entity(
       EXPORTING
         i_nfeitem    = it_nfeitem
         i_icms00     = it_icms00
         i_icms02     = it_icms02
         i_icms10     = it_icms10
         i_icms15     = it_icms15
         i_icms20     = it_icms20
         i_icms30     = it_icms30
         i_icms40     = it_icms40
         i_icms51     = it_icms51
         i_icms53     = it_icms53
         i_icms60     = it_icms60
         i_icms61     = it_icms61
         i_icms70     = it_icms70
         i_icms90     = it_icms90
         i_icmsst     = it_icmsst
         i_icmspart   = it_icmspart
         i_ipi        = it_ipi
         i_ii         = it_ii
         i_pis        = it_pis
         i_pisst      = it_pisst
         i_cofins     = it_cofins
         i_cofinsst   = it_cofinsst
         i_icmsufdest = it_icmsufdest
       IMPORTING
         e_entity     = DATA(lt_nfemonitori)
     ).

     IF it_nfeheader IS NOT INITIAL.
       DATA lt_final_nfeheader TYPE tt_nfeheader.

       SELECT id FROM /EXEDMINB/t_nfeheader
         FOR ALL ENTRIES IN @it_nfeheader
         WHERE id EQ @it_nfeheader-Id
         INTO TABLE @DATA(lt_nfe_ja_registrada).

       LOOP AT it_nfeheader INTO DATA(ls_nfeheader).
         IF lines( lt_nfe_ja_registrada ) GT 0 AND
            line_exists( lt_nfe_ja_registrada[ id = ls_nfeheader-Id ] ).
           DELETE lt_nfeitem WHERE id = ls_nfeheader-Id.

           CONTINUE.
         ENDIF.

         APPEND ls_nfeheader TO lt_final_nfeheader ASSIGNING FIELD-SYMBOL(<f_nfeheader>).

         APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                         Etapa = 0001
                         Status = 3
                         Descricao = lcl_tools=>new_message(
                                       number   = 100
                                       severity = lcl_tools=>ms-success
                                     )->if_message~get_text( ) ) TO lt_historico.

         <f_nfeheader>-processo = 'Compra de Material'.
         <f_nfeheader>-atividade = 100.

         "Valida Status NF
         IF line_exists( it_nfeprot[ Id = <f_nfeheader>-Id ] ).
           IF it_nfeprot[ Id = <f_nfeheader>-Id ]-cStat = '100'.
             "NF liberada
             <f_nfeheader>-statusProc = 3.
             APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                             Etapa = <f_nfeheader>-atividade
                             Status = <f_nfeheader>-statusProc
                             Descricao = lcl_tools=>new_message(
                                                     number   = 101
                                                     severity = lcl_tools=>ms-success
                                         )->if_message~get_text( ) ) TO lt_historico.

           ELSE.
             "NF não está liberada
             <f_nfeheader>-statusProc = 1.
             APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                             Etapa = <f_nfeheader>-atividade
                             Status = <f_nfeheader>-statusProc
                             Descricao = lcl_tools=>new_message(
                                                     number   = 001
                                                     severity = lcl_tools=>ms-error
                                         )->if_message~get_text( ) ) TO lt_historico.
           ENDIF.

         ELSE.
           "Não foi possivel determinar o status da NF
           <f_nfeheader>-statusProc = 1.
           APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                           Etapa = <f_nfeheader>-atividade
                           Status = <f_nfeheader>-statusProc
                           Descricao = lcl_tools=>new_message(
                                                   number   = 001
                                                   severity = lcl_tools=>ms-error
                                       )->if_message~get_text( ) ) TO lt_historico.
         ENDIF.


         CHECK <f_nfeheader>-statusProc = 3.

         <f_nfeheader>-atividade = 200.
         DATA(ls_nfemonitorh) = me->map_nfeh_tables_to_entity( i_nfeheader = <f_nfeheader>
                                                               i_nfeissuer = COND #( WHEN line_exists( it_nfeissue[ id = <f_nfeheader>-Id ] ) THEN it_nfeissue[ id = <f_nfeheader>-Id ] )
                                                               i_nferecipient = COND #( WHEN line_exists( it_nferecip[ id = <f_nfeheader>-Id ] ) THEN it_nferecip[ id = <f_nfeheader>-Id ] )
                                                               i_nfeicmstaxtot = COND #( WHEN line_exists( it_icmstax_tot[ id = <f_nfeheader>-Id ] ) THEN it_icmstax_tot[ id = <f_nfeheader>-Id ] )
                                                               i_nfeprotocolo = COND #( WHEN line_exists( it_nfeprot[ id = <f_nfeheader>-Id ] ) THEN it_nfeprot[ id = <f_nfeheader>-Id ] ) ).


         "Determina Empresa e Local de negocio a partir do destinario
         CLEAR: failed, mapped, reported.
         me->determina_empresa( CHANGING cs_header = ls_nfemonitorh
                                         mapped    = mapped
                                         failed    = failed
                                         reported  = reported ).

         IF failed-_nfemonitorh IS NOT INITIAL.
           <f_nfeheader>-statusProc = 1.
           lt_historico = VALUE #( BASE lt_historico
                                   FOR line IN reported-_nfemonitorh
                                   ( IdNFe = <f_nfeheader>-Id
                                     Etapa = <f_nfeheader>-atividade
                                     Status = <f_nfeheader>-statusProc
                                     Descricao = line-%msg->if_message~get_text( ) ) ).
         ENDIF.


         CHECK <f_nfeheader>-statusProc = 3.
         <f_nfeheader>-bukrs = ls_nfemonitorh-empresa.
         <f_nfeheader>-branch = ls_nfemonitorh-localdenegocio.



         ""Atribução Pedido/Item (validacao_geral)
         CLEAR: failed, mapped, reported.

         DATA(itens_sem_pedido) = me->validacao_geral(
           EXPORTING
             is_header = ls_nfemonitorh
             it_items  = VALUE #( FOR item IN lt_nfemonitori WHERE ( ChaveNFe = <f_nfeheader>-Id ) ( item ) )
           CHANGING
             mapped    = mapped
             failed    = failed
             reported  = reported
         ).

         IF failed-_nfemonitorh IS NOT INITIAL.
           <f_nfeheader>-statusProc = 1.
           lt_historico = VALUE #( BASE lt_historico
                                   FOR line IN reported-_nfemonitorh
                                   ( IdNFe = <f_nfeheader>-Id
                                     Etapa = <f_nfeheader>-atividade
                                     Status = <f_nfeheader>-statusProc
                                     Descricao = line-%msg->if_message~get_text( ) ) ).

         ELSEIF itens_sem_pedido EQ abap_true.
           <f_nfeheader>-statusProc = 2.
           APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                           Etapa = <f_nfeheader>-atividade
                           Status = <f_nfeheader>-statusProc
                           Descricao = lcl_tools=>new_message(
                                                   number   = 004
                                                   severity = lcl_tools=>ms-warning
                                       )->if_message~get_text( ) ) TO lt_historico.
         ENDIF.

         CHECK <f_nfeheader>-statusProc = 3.

         <f_nfeheader>-atividade = 300.
         APPEND VALUE #( IdNFe = <f_nfeheader>-Id
                         Etapa = <f_nfeheader>-atividade
                         Status = <f_nfeheader>-statusProc
                         Descricao = lcl_tools=>new_message(
                                                  number   = 102
                                                  severity = lcl_tools=>ms-success
                                     )->if_message~get_text( ) ) TO lt_historico.

         "Validação Impostos

       ENDLOOP.

       MODIFY /EXEDMINB/t_nfeheader FROM TABLE @lt_final_nfeheader.
     ENDIF.

     IF it_nfeissue IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeissuer FROM TABLE @it_nfeissue.
     ENDIF.

     IF it_nfeissueaddr IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeissueraddr FROM TABLE @it_nfeissueaddr.
     ENDIF.

     IF it_nferecip IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nferecipient FROM TABLE @it_nferecip.
     ENDIF.

     IF it_nferecipaddr IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nferecipaddr FROM TABLE @it_nferecipaddr.
     ENDIF.

     IF it_nfeitem IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeitem FROM TABLE @lt_nfeitem.
     ENDIF.

     IF it_icms00 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms00 FROM TABLE @it_icms00.
     ENDIF.

     IF it_icms02 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms02 FROM TABLE @it_icms02.
     ENDIF.

     IF it_icms10 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms10 FROM TABLE @it_icms10.
     ENDIF.

     IF it_icms15 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms15 FROM TABLE @it_icms15.
     ENDIF.

     IF it_icms20 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms20 FROM TABLE @it_icms20.
     ENDIF.

     IF it_icms30 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms30 FROM TABLE @it_icms30.
     ENDIF.

     IF it_icms40 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms40 FROM TABLE @it_icms40.
     ENDIF.

     IF it_icms51 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms51 FROM TABLE @it_icms51.
     ENDIF.

     IF it_icms53 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms53 FROM TABLE @it_icms53.
     ENDIF.

     IF it_icms60 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms60 FROM TABLE @it_icms60.
     ENDIF.

     IF it_icms61 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms61 FROM TABLE @it_icms61.
     ENDIF.

     IF it_icms70 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms70 FROM TABLE @it_icms70.
     ENDIF.

     IF it_icms90 IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicms90 FROM TABLE @it_icms90.
     ENDIF.

     IF it_icmsst IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxicmsst FROM TABLE @it_icmsst.
     ENDIF.

     IF it_icmspart IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetxicmspart FROM TABLE @it_icmspart.
     ENDIF.

     IF it_ii IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxii FROM TABLE @it_ii.
     ENDIF.

     IF it_ipi IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxipi FROM TABLE @it_ipi.
     ENDIF.

     IF it_cofins IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxcofins FROM TABLE @it_cofins.
     ENDIF.

     IF it_pis IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxpis FROM TABLE @it_pis.
     ENDIF.

     IF it_pisst IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxpisst FROM TABLE @it_pisst.
     ENDIF.

     IF it_cofinsst IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetxcofinsst FROM TABLE @it_cofinsst.
     ENDIF.

     IF it_icmsufdest IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeicmsufdest FROM TABLE @it_icmsufdest.
     ENDIF.

     IF it_icmstax_tot IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeicmstaxTot FROM TABLE @it_icmstax_tot.
     ENDIF.

     IF it_transp IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetransport FROM TABLE @it_transp.
     ENDIF.

     IF it_carrier IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfecarrier FROM TABLE @it_carrier.
     ENDIF.

     IF it_rettransp IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetranspret FROM TABLE @it_rettransp.
     ENDIF.

     IF it_veh IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetranspveh FROM TABLE @it_veh.
     ENDIF.

     IF it_tow IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetransptow FROM TABLE @it_tow.
     ENDIF.

     IF it_vol IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetranspvol FROM TABLE @it_vol.
     ENDIF.

     IF it_seal IS NOT INITIAL.
       INSERT /EXEDMINB/t_securityseal FROM TABLE @it_seal.
     ENDIF.

     IF it_invoice IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeinvoice FROM TABLE @it_invoice.
     ENDIF.

     IF it_install IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeinstallm FROM TABLE @it_install.
     ENDIF.

     IF it_payment IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfepayment FROM TABLE @it_payment.
     ENDIF.

     IF it_paycard IS NOT INITIAL.
       MODIFY /EXEDMINB/t_paymentcard FROM TABLE @it_paycard.
     ENDIF.

     IF it_addinform IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfeaddinform FROM TABLE @it_addinform.
     ENDIF.

     IF it_taxinform IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetaxinform FROM TABLE @it_taxinform.
     ENDIF.

     IF it_txpayerinf IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfetxpayerinf FROM TABLE @it_txpayerinf.
     ENDIF.

     IF it_legprocref IS NOT INITIAL.
       MODIFY /EXEDMINB/t_nfelegprocref FROM TABLE @it_legprocref.
     ENDIF.

     IF it_nfeprot IS NOT INITIAL.
       MODIFY /EXEDMINB/T_NFEProtocolo FROM TABLE @it_nfeprot.
     ENDIF.

     IF it_files IS NOT INITIAL.
       MODIFY /exedminb/t_nfefiles FROM TABLE @it_files.
     ENDIF.

     IF lt_historico IS NOT INITIAL.
       MODIFY ENTITIES OF /exedminb/i_historico
          ENTITY Historico
          CREATE FIELDS ( IdNFe Etapa Status Descricao )
          WITH VALUE #( FOR line_hist IN lt_historico INDEX INTO lv_idx ( %cid = |Hist_Reg_{ line_hist-IdNfe }_{ lv_idx }|
                                                                          Id = line_hist-Id
                                                                          IdNfe = line_hist-IdNfe
                                                                          IdHistorico = line_hist-IdHistorico
                                                                          Etapa = line_hist-Etapa
                                                                          Status = line_hist-Status
                                                                          Descricao = line_hist-Descricao ) ).
     ENDIF.

   ENDMETHOD.