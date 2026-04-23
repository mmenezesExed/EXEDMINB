   METHOD map_entity_to_nfeh_tables.

     e_nfeheader = CORRESPONDING #( i_entity
        MAPPING
          Id         = ChaveNFe
          statusProc = Status
          bukrs      = Empresa
          branch     = LocalDeNegocio
          processo   = ProcessoSAP
          atividade  = Atividade
          nNF        = NumeroNFe
          serie      = Serie
          dhEmi      = DataEmissao
          migo       = EntradaMercadoria
          miro       = Fatura
          delivery   = Delivery ).

     e_nfeprotocolo = CORRESPONDING #( i_entity
       MAPPING
         id     = ChaveNFe
         cStat  = StatusNFe ).

     e_nfeissuer = CORRESPONDING #( i_entity
       MAPPING
         id     = ChaveNFe
         cnpj   = Emitente
         xNome  = NomeEmitente ).

     e_nferecipient = CORRESPONDING #( i_entity
       MAPPING
         id        = ChaveNFe
         cnpj_cpf  = Destinatario
         xNome     = NomeDestinatario ).

     e_nfeicmstaxtot = CORRESPONDING #( i_entity
       MAPPING
         id     = ChaveNFe
         vNF    = ValorTotalNFe
         vICMS  = ValorTotalICMS
         vIPI   = ValorTotalIPI
         vST    = ValorTotalICMSST
         vFrete = ValorFrete
         vSeg   = ValorSeguro
         vOutro = ValorOutrasDesp ).

   ENDMETHOD.