 CLASS /exedminb/cl_nfe_inb_processor DEFINITION
  PUBLIC
  FOR BEHAVIOR OF /exedminb/i_nfemonitorh.

   PUBLIC SECTION.
     TYPES: BEGIN OF y_fields_chngs_header,
              id        TYPE /exedminb/t_nfeheader-Id,
              atividade TYPE /exedminb/t_nfeheader-atividade,
              cStat     TYPE /EXEDMINB/T_NFEProtocolo-cStat,
            END OF y_fields_chngs_header.

     TYPES: y_data_itens_div TYPE TABLE OF /exedminb/i_nfeitemdiv.
     TYPES: y_data_itens TYPE TABLE OF /EXEDMINB/I_NFeMonitorI.
     TYPES: y_data_header TYPE TABLE OF /EXEDMINB/I_NFeMonitorH.
     TYPES: y_keys_header TYPE TABLE FOR READ IMPORT /exedminb/i_nfemonitorh.
     TYPES: y_keys_itens TYPE TABLE FOR READ IMPORT /exedminb/i_nfemonitori.
     TYPES: y_dividir_itens_key TYPE TABLE FOR ACTION IMPORT /exedminb/i_nfemonitori~dividir.
     TYPES: y_eliminar_itens_key TYPE TABLE FOR ACTION IMPORT /exedminb/i_nfemonitori~eliminar.
     TYPES: yt_failed TYPE RESPONSE FOR FAILED EARLY /exedminb/i_nfemonitorh.
     TYPES: yt_resported TYPE RESPONSE FOR REPORTED EARLY /exedminb/i_nfemonitorh.
     TYPES: yt_mapped TYPE RESPONSE FOR MAPPED EARLY /exedminb/i_nfemonitorh.


     TYPES: tt_nfeheader    TYPE STANDARD TABLE OF /EXEDMINB/t_nfeheader,
            tt_nfeissue     TYPE STANDARD TABLE OF /EXEDMINB/t_nfeissuer,
            tt_nfeissueaddr TYPE STANDARD TABLE OF /EXEDMINB/t_nfeissueraddr,
            tt_nferecip     TYPE STANDARD TABLE OF /EXEDMINB/t_nferecipient,
            tt_nferecipaddr TYPE STANDARD TABLE OF /EXEDMINB/t_nferecipaddr,
            tt_nfeitem      TYPE STANDARD TABLE OF /EXEDMINB/t_nfeitem,
            tt_icms00       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms00,
            tt_icms02       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms02,
            tt_icms10       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms10,
            tt_icms15       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms15,
            tt_icms20       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms20,
            tt_icms30       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms30,
            tt_icms40       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms40,
            tt_icms51       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms51,
            tt_icms53       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms53,
            tt_icms60       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms60,
            tt_icms61       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms61,
            tt_icms70       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms70,
            tt_icms90       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicms90,
            tt_icmsst       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxicmsst,
            tt_icmspart     TYPE STANDARD TABLE OF /EXEDMINB/t_nfetxicmspart,
            tt_ii           TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxii,
            tt_ipi          TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxipi,
            tt_cofins       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxcofins,
            tt_pis          TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxpis,
            tt_pisst        TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxpisst,
            tt_cofinsst     TYPE STANDARD TABLE OF /EXEDMINB/t_nfetxcofinsst,
            tt_icmsufdest   TYPE STANDARD TABLE OF /EXEDMINB/t_nfeicmsufdest,
            tt_icmstax_tot  TYPE STANDARD TABLE OF /EXEDMINB/t_nfeicmstaxTot,
            tt_transp       TYPE STANDARD TABLE OF /EXEDMINB/t_nfetransport,
            tt_carrier      TYPE STANDARD TABLE OF /EXEDMINB/t_nfecarrier,
            tt_rettransp    TYPE STANDARD TABLE OF /EXEDMINB/t_nfetranspret,
            tt_veh          TYPE STANDARD TABLE OF /EXEDMINB/t_nfetranspveh,
            tt_tow          TYPE STANDARD TABLE OF /EXEDMINB/t_nfetransptow,
            tt_vol          TYPE STANDARD TABLE OF /EXEDMINB/t_nfetranspvol,
            tt_seal         TYPE STANDARD TABLE OF /EXEDMINB/t_securityseal,
            tt_invoice      TYPE STANDARD TABLE OF /EXEDMINB/t_nfeinvoice,
            tt_install      TYPE STANDARD TABLE OF /EXEDMINB/t_nfeinstallm,
            tt_payment      TYPE STANDARD TABLE OF /EXEDMINB/t_nfepayment,
            tt_paycard      TYPE STANDARD TABLE OF /EXEDMINB/t_paymentcard,
            tt_addinform    TYPE STANDARD TABLE OF /EXEDMINB/t_nfeaddinform,
            tt_taxinform    TYPE STANDARD TABLE OF /EXEDMINB/t_nfetaxinform,
            tt_txpayerinf   TYPE STANDARD TABLE OF /EXEDMINB/t_nfetxpayerinf,
            tt_legprocref   TYPE STANDARD TABLE OF /EXEDMINB/t_nfelegprocref,
            tt_nfeprot      TYPE STANDARD TABLE OF /EXEDMINB/t_nfeprotocolo,
            tt_files        TYPE STANDARD TABLE OF /exedminb/t_nfefiles,
            tt_delivery     TYPE STANDARD TABLE OF /exedminb/i_nfeminbdelivery.


     METHODS dividir_item IMPORTING it_keys  TYPE y_dividir_itens_key
                          CHANGING  mapped   TYPE yt_mapped
                                    failed   TYPE yt_failed
                                    reported TYPE yt_resported .
     METHODS eliminar_item IMPORTING it_keys TYPE y_eliminar_itens_key.
     METHODS executar_migo IMPORTING is_header TYPE /exedminb/i_nfemonitorh
                                     it_items  TYPE y_data_itens
                           CHANGING  mapped    TYPE yt_mapped
                                     failed    TYPE yt_failed
                                     reported  TYPE yt_resported.
     METHODS executar_miro IMPORTING is_header TYPE /exedminb/i_nfemonitorh
                                     it_items  TYPE y_data_itens
                           CHANGING  mapped    TYPE yt_mapped
                                     failed    TYPE yt_failed
                                     reported  TYPE yt_resported.

     METHODS revalida_autorizacao IMPORTING iv_chave        TYPE /exedminb/i_nfemonitorh-ChaveNFe
                                            is_busca_status TYPE abap_boolean
                                  CHANGING  cv_cStatus      TYPE /EXEDMINB/T_NFEProtocolo-cStat
                                            mapped          TYPE yt_mapped
                                            failed          TYPE yt_failed
                                            reported        TYPE yt_resported.

     METHODS Validacao_Geral IMPORTING is_header               TYPE /exedminb/i_nfemonitorh
                                       it_items                TYPE y_data_itens
                             CHANGING  mapped                  TYPE yt_mapped
                                       failed                  TYPE yt_failed
                                       reported                TYPE yt_resported
                             RETURNING VALUE(itens_sem_pedido) TYPE abap_boolean.

     METHODS determina_empresa CHANGING cs_header TYPE /exedminb/i_nfemonitorh
                                        mapped    TYPE yt_mapped
                                        failed    TYPE yt_failed
                                        reported  TYPE yt_resported.

     METHODS cria_delivery IMPORTING is_header       TYPE /exedminb/i_nfemonitorh
                                     it_items        TYPE y_data_itens
                           CHANGING  mapped          TYPE yt_mapped
                                     failed          TYPE yt_failed
                                     reported        TYPE yt_resported
                           RETURNING VALUE(delivery) TYPE string.

     METHODS atualizar_qtd_delivery IMPORTING it_delivery TYPE tt_delivery
                                    CHANGING  mapped      TYPE yt_mapped
                                              failed      TYPE yt_failed
                                              reported    TYPE yt_resported.

     METHODS entrada_deposito IMPORTING iv_delivery TYPE /exedminb/i_nfeminbdelivery-Delivery
                              CHANGING  mapped      TYPE yt_mapped
                                        failed      TYPE yt_failed
                                        reported    TYPE yt_resported.

     METHODS entrada_mercadoria IMPORTING iv_delivery TYPE /exedminb/i_nfeminbdelivery-Delivery
                                CHANGING  mapped      TYPE yt_mapped
                                          failed      TYPE yt_failed
                                          reported    TYPE yt_resported.

     METHODS inicializar_novas_nfs
       IMPORTING
         it_nfeheader    TYPE tt_nfeheader
         it_nfeissue     TYPE tt_nfeissue
         it_nfeissueaddr TYPE tt_nfeissueaddr
         it_nferecip     TYPE tt_nferecip
         it_nferecipaddr TYPE tt_nferecipaddr
         it_nfeitem      TYPE tt_nfeitem
         it_icms00       TYPE tt_icms00
         it_icms02       TYPE tt_icms02
         it_icms10       TYPE tt_icms10
         it_icms15       TYPE tt_icms15
         it_icms20       TYPE tt_icms20
         it_icms30       TYPE tt_icms30
         it_icms40       TYPE tt_icms40
         it_icms51       TYPE tt_icms51
         it_icms53       TYPE tt_icms53
         it_icms60       TYPE tt_icms60
         it_icms61       TYPE tt_icms61
         it_icms70       TYPE tt_icms70
         it_icms90       TYPE tt_icms90
         it_icmsst       TYPE tt_icmsst
         it_icmspart     TYPE tt_icmspart
         it_ii           TYPE tt_ii
         it_ipi          TYPE tt_ipi
         it_cofins       TYPE tt_cofins
         it_pis          TYPE tt_pis
         it_pisst        TYPE tt_pisst
         it_cofinsst     TYPE tt_cofinsst
         it_icmsufdest   TYPE tt_icmsufdest
         it_icmstax_tot  TYPE tt_icmstax_tot
         it_transp       TYPE tt_transp
         it_carrier      TYPE tt_carrier
         it_rettransp    TYPE tt_rettransp
         it_veh          TYPE tt_veh
         it_tow          TYPE tt_tow
         it_vol          TYPE tt_vol
         it_seal         TYPE tt_seal
         it_invoice      TYPE tt_invoice
         it_install      TYPE tt_install
         it_payment      TYPE tt_payment
         it_paycard      TYPE tt_paycard
         it_addinform    TYPE tt_addinform
         it_taxinform    TYPE tt_taxinform
         it_txpayerinf   TYPE tt_txpayerinf
         it_legprocref   TYPE tt_legprocref
         it_nfeprot      TYPE tt_nfeprot
         it_files        TYPE tt_files.


     METHODS map_nfeh_tables_to_entity IMPORTING i_nfeheader     TYPE /exedminb/t_nfeheader
                                                 i_nfeissuer     TYPE /EXEDMINB/t_NFEISSUER
                                                 i_nferecipient  TYPE /exedminb/t_nferecipient
                                                 i_nfeicmstaxtot TYPE /EXEDMINB/t_NFEICMSTAXTOT
                                                 i_NFEProtocolo  TYPE /EXEDMINB/T_NFEProtocolo
                                       RETURNING VALUE(r_entity) TYPE /exedminb/i_nfemonitorh.

     METHODS map_entity_to_nfeh_tables
       IMPORTING
         i_entity        TYPE /exedminb/i_nfemonitorh
       EXPORTING
         e_nfeheader     TYPE /exedminb/t_nfeheader
         e_nfeissuer     TYPE /EXEDMINB/t_NFEISSUER
         e_nferecipient  TYPE /exedminb/t_nferecipient
         e_nfeicmstaxtot TYPE /EXEDMINB/t_NFEICMSTAXTOT
         e_NFEProtocolo  TYPE /EXEDMINB/T_NFEProtocolo.

     METHODS map_nfei_tables_to_entity IMPORTING i_nfeitem    TYPE tt_nfeitem
                                                 i_icms00     TYPE tt_icms00
                                                 i_icms02     TYPE tt_icms02
                                                 i_icms10     TYPE tt_icms10
                                                 i_icms15     TYPE tt_icms15
                                                 i_icms20     TYPE tt_icms20
                                                 i_icms30     TYPE tt_icms30
                                                 i_icms40     TYPE tt_icms40
                                                 i_icms51     TYPE tt_icms51
                                                 i_icms53     TYPE tt_icms53
                                                 i_icms60     TYPE tt_icms60
                                                 i_icms61     TYPE tt_icms61
                                                 i_icms70     TYPE tt_icms70
                                                 i_icms90     TYPE tt_icms90
                                                 i_icmsst     TYPE tt_icmsst
                                                 i_icmspart   TYPE tt_icmspart
                                                 i_ipi        TYPE tt_ipi
                                                 i_ii         TYPE tt_ii
                                                 i_pis        TYPE tt_pis
                                                 i_pisst      TYPE tt_pisst
                                                 i_cofins     TYPE tt_cofins
                                                 i_cofinsst   TYPE tt_cofinsst
                                                 i_icmsufdest TYPE tt_icmsufdest
                                       EXPORTING e_entity     TYPE y_data_itens.

     METHODS simula_impostos
       IMPORTING
         is_header TYPE /exedminb/i_nfemonitorh
         it_items  TYPE /exedminb/cl_nfe_inb_processor=>y_data_itens
       CHANGING
         mapped    TYPE /exedminb/cl_nfe_inb_processor=>yt_mapped
         failed    TYPE /exedminb/cl_nfe_inb_processor=>yt_failed
         reported  TYPE /exedminb/cl_nfe_inb_processor=>yt_resported.
