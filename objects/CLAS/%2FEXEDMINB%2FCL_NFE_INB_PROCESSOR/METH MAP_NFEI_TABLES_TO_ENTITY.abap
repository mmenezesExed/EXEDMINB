   METHOD map_nfei_tables_to_entity.
     e_entity = VALUE #( FOR nfeitem IN i_nfeitem ( ChaveNFe = nfeitem-Id
                                                    ItemNFe = nfeitem-ItemId
                                                    Pedido = nfeitem-xPed
                                                    ItemPedido = nfeitem-nItemPed
                                                    ncm = nfeitem-ncm
                                                    cfop = nfeitem-cfop
                                                    Quantidade = nfeitem-qCom
                                                    ValorUnitario = nfeitem-vUnCom
                                                    UnidadeMedida = nfeitem-uCom

                                                    Origem = COND #(
                                                                WHEN line_exists( i_icms00[ Id = nfeitem-Id ] ) THEN i_icms00[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms02[ Id = nfeitem-Id ] ) THEN i_icms02[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms10[ Id = nfeitem-Id ] ) THEN i_icms10[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms15[ Id = nfeitem-Id ] ) THEN i_icms15[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms20[ Id = nfeitem-Id ] ) THEN i_icms20[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms30[ Id = nfeitem-Id ] ) THEN i_icms30[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms40[ Id = nfeitem-Id ] ) THEN i_icms40[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms51[ Id = nfeitem-Id ] ) THEN i_icms51[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms53[ Id = nfeitem-Id ] ) THEN i_icms53[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms60[ Id = nfeitem-Id ] ) THEN i_icms60[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms61[ Id = nfeitem-Id ] ) THEN i_icms61[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms70[ Id = nfeitem-Id ] ) THEN i_icms70[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icms90[ Id = nfeitem-Id ] ) THEN i_icms90[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icmspart[ Id = nfeitem-Id ] ) THEN i_icmspart[ Id = nfeitem-Id ]-cst
                                                                WHEN line_exists( i_icmsst[ Id = nfeitem-Id ] ) THEN i_icmsst[ Id = nfeitem-Id ]-cst )

                                                    AliquotaICMS = COND #(
                                                                     WHEN line_exists( i_icms00[ Id = nfeitem-Id ] ) THEN i_icms00[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icms10[ Id = nfeitem-Id ] ) THEN i_icms10[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icms20[ Id = nfeitem-Id ] ) THEN i_icms20[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icms51[ Id = nfeitem-Id ] ) THEN i_icms51[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icms70[ Id = nfeitem-Id ] ) THEN i_icms70[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icms90[ Id = nfeitem-Id ] ) THEN i_icms90[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icmspart[ Id = nfeitem-Id ] ) THEN i_icmspart[ Id = nfeitem-Id ]-pICMS
                                                                     WHEN line_exists( i_icmsst[ Id = nfeitem-Id ] ) THEN i_icmsst[ Id = nfeitem-Id ]-pICMS )

                                                    ValorICMS = COND #(
                                                                     WHEN line_exists( i_icms00[ Id = nfeitem-Id ] ) THEN i_icms00[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icms10[ Id = nfeitem-Id ] ) THEN i_icms10[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icms20[ Id = nfeitem-Id ] ) THEN i_icms20[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icms51[ Id = nfeitem-Id ] ) THEN i_icms51[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icms70[ Id = nfeitem-Id ] ) THEN i_icms70[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icms90[ Id = nfeitem-Id ] ) THEN i_icms90[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icmspart[ Id = nfeitem-Id ] ) THEN i_icmspart[ Id = nfeitem-Id ]-vICMS
                                                                     WHEN line_exists( i_icmsst[ Id = nfeitem-Id ] ) THEN i_icmsst[ Id = nfeitem-Id ]-vICMS )

                                                    AliquotaIPI = COND #( WHEN line_exists( i_ipi[ Id = nfeitem-Id ] ) THEN i_ipi[ Id = nfeitem-Id ]-pIPI )
                                                    ValorIPI = COND #( WHEN line_exists( i_ipi[ Id = nfeitem-Id ] ) THEN i_ipi[ Id = nfeitem-Id ]-vIPI ) ) ).

   ENDMETHOD.