   METHOD get_tax_from_response.
     " Formato esperado do Avalara:
     " {"lines":[{"lineNumber":1,"taxes":[{"taxType":"ICMS","taxValue":100.00},...]},...]}

     " 1. Localizar bloco do item pelo lineNumber
     DATA(lv_line_marker) = |"lineNumber":| && iv_lineid.
     DATA(lv_pos_line)    = find( val = iv_json sub = lv_line_marker ).
     IF lv_pos_line < 0.
       rv_value = 0.
       RETURN.
     ENDIF.

     " 2. Trabalhar apenas no slice a partir deste item
     DATA(lv_slice) = iv_json+lv_pos_line.

     " 3. Localizar o taxType dentro do slice
     DATA(lv_tax_marker) = |"taxType":"| && iv_taxtype && |","taxValue":|.
     DATA(lv_pos_tax)    = find( val = lv_slice sub = lv_tax_marker ).
     IF lv_pos_tax < 0.
       rv_value = 0.
       RETURN.
     ENDIF.

     " 4. Extrair o valor numérico após o marcador
     DATA(lv_after) = lv_slice + ( lv_pos_tax + strlen( lv_tax_marker ) ).
*     DATA(lv_end)   = find( val = lv_after regex = '[,\}\]]' ).
*     IF lv_end > 0.
*       rv_value = CONV wrbtr( lv_after(lv_end) ).
*     ENDIF.

   ENDMETHOD.