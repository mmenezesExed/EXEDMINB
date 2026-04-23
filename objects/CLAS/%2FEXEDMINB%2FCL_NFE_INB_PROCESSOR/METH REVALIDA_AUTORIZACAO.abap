   METHOD revalida_autorizacao.
     IF is_busca_status EQ abap_true.
       "Busca status NF
       TRY.
           /exedminb/cl_tax_integ_hub=>get_nfe_xml( EXPORTING i_accessKey   = CONV string( iv_chave )
                                                    IMPORTING e_xml_xstring = DATA(nfe_xstring) ).

           IF nfe_xstring IS NOT INITIAL.
             cv_cStatus = /exedminb/cl_tax_integ_hub=>extract_status_xml( EXPORTING i_xml_xstring = nfe_xstring ).
           ENDIF.

         CATCH cx_root INTO DATA(oref_error_nfe_status_update).
           failed-_nfemonitorh = VALUE #( ( %fail = VALUE #( cause = if_abap_behv=>cause-unauthorized )
                                          %key = VALUE #( chavenfe = iv_chave )
                                          %action-etapa_600 = if_abap_behv=>mk-on ) ).
           reported-_nfemonitorh = VALUE #( ( %key = VALUE #( chavenfe = iv_chave )
                                              %msg = lcl_tools=>new_message(
                                                       number   = 021
                                                       severity = lcl_tools=>ms-information ) ) ).

           RETURN.

       ENDTRY.
     ENDIF.
   ENDMETHOD.