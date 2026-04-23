   METHOD map_nfeh_tables_to_entity.
     r_entity = CORRESPONDING #( i_nfeheader
        MAPPING
          ChaveNFe           = Id
          Status             = statusProc
          Empresa            = bukrs
          LocalDeNegocio     = branch
          ProcessoSAP        = processo
          Atividade          = atividade
          NumeroNFe          = nNF
          Serie              = serie
          DataEmissao        = dhEmi
          EntradaMercadoria  = migo
          Fatura             = miro
          Delivery           = delivery ).

     r_entity = CORRESPONDING #(
         BASE ( r_entity )
         i_nfeprotocolo
       MAPPING
         StatusNFe = cStat ).

     r_entity = CORRESPONDING #(
         BASE ( r_entity )
         i_nfeissuer
       MAPPING
         Emitente      = cnpj
         NomeEmitente  = xNome ).

     r_entity = CORRESPONDING #(
         BASE ( r_entity )
         i_nferecipient
       MAPPING
         Destinatario      = cnpj_cpf
         NomeDestinatario  = xNome ).

     r_entity = CORRESPONDING #(
         BASE ( r_entity )
         i_nfeicmstaxtot
       MAPPING
         ValorTotalNFe     = vNF
         ValorTotalICMS    = vICMS
         ValorTotalIPI     = vIPI
         ValorTotalICMSST  = vST
         ValorFrete        = vFrete
         ValorSeguro       = vSeg
         ValorOutrasDesp   = vOutro ).
   ENDMETHOD.