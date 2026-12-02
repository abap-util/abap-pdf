CLASS ltcl_crypt DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " The vectors of the standards; a whole encrypted file was opened out
    " of band with qpdf and pypdf, with the user and the owner password

    METHODS aes_fips_197            FOR TESTING.
    METHODS aes_cbc_padding         FOR TESTING.
    METHODS rc4_vector              FOR TESTING.
    METHODS md5_raw                 FOR TESTING.
    METHODS literal_strings         FOR TESTING.
    METHODS dictionary              FOR TESTING.
    METHODS strings_of_an_object    FOR TESTING.
    METHODS encrypted_document      FOR TESTING.
    METHODS refused                 FOR TESTING.

ENDCLASS.

CLASS ltcl_crypt IMPLEMENTATION.

  METHOD aes_fips_197.
    " FIPS-197, appendix C.1
    DATA temp1 TYPE xstring.
    DATA temp2 TYPE xstring.
    DATA temp3 TYPE xstring.
    temp1 = `69C4E0D86A7B0430D8CDB78070B4C55A`.
    temp2 = `000102030405060708090A0B0C0D0E0F`.
    temp3 = `00112233445566778899AABBCCDDEEFF`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp1
        act = zabaputil_cl_util_pdf_crypt=>aes_block( key = temp2
                                                 val = temp3 ) ).
  ENDMETHOD.

  METHOD aes_cbc_padding.
    " 16 bytes and a block of padding: two blocks; the first is the one of
    " ECB with an IV of zeros
    DATA temp2 TYPE xstring.
    DATA temp5 TYPE xstring.
    DATA temp7 TYPE xstring.
    DATA lv_cipher TYPE xstring.
    DATA lv_first TYPE xstring.
    DATA temp3 TYPE xstring.
    DATA temp4 TYPE xstring.
    DATA temp6 TYPE xstring.
    DATA temp8 TYPE xstring.
    temp2 = `000102030405060708090A0B0C0D0E0F`.
    temp5 = `00000000000000000000000000000000`.
    temp7 = `00112233445566778899AABBCCDDEEFF`.
    lv_cipher = zabaputil_cl_util_pdf_crypt=>aes_cbc( key = temp2
                                                       iv  = temp5
                                                       val = temp7 ).
    cl_abap_unit_assert=>assert_equals( exp = 32 act = xstrlen( lv_cipher ) ).
    lv_first = lv_cipher(16).
    temp3 = `69C4E0D86A7B0430D8CDB78070B4C55A`.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = lv_first ).
    " nothing: one block of padding
    temp4 = `000102030405060708090A0B0C0D0E0F`.
    temp6 = `00000000000000000000000000000000`.
    temp8 = ``.
    cl_abap_unit_assert=>assert_equals(
        exp = 16
        act = xstrlen( zabaputil_cl_util_pdf_crypt=>aes_cbc( key = temp4
                                                        iv  = temp6
                                                        val = temp8 ) ) ).
  ENDMETHOD.

  METHOD rc4_vector.
    " Key / Plaintext
    DATA temp5 TYPE xstring.
    DATA temp7 TYPE xstring.
    DATA temp9 TYPE xstring.
    temp5 = `BBF316E8D940AF0AD3`.
    temp7 = `4B6579`.
    temp9 = `506C61696E74657874`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp5
        act = zabaputil_cl_util_pdf_crypt=>rc4( key = temp7
                                           val = temp9 ) ).
  ENDMETHOD.

  METHOD md5_raw.
    DATA temp6 TYPE xstring.
    DATA temp8 TYPE xstring.
    temp6 = `900150983CD24FB0D6963F7D28E17F72`.
    temp8 = `616263`.
    cl_abap_unit_assert=>assert_equals(
        exp = temp6
        act = zabaputil_cl_util_pdf_context=>hash_calculate_raw( val       = temp8
                                                             algorithm = `MD5` ) ).
  ENDMETHOD.

  METHOD literal_strings.
    " escapes, an octal code, a bracket
    DATA temp7 TYPE xstring.
    temp7 = `410A28295C0A42`.
    cl_abap_unit_assert=>assert_equals( exp = temp7
                                        act = zabaputil_cl_util_pdf_crypt=>literal_bytes( `A\n\(\)\\\012B` ) ).
  ENDMETHOD.

  METHOD dictionary.
    DATA lo_crypt TYPE REF TO zabaputil_cl_util_pdf_crypt.
    DATA lv_dict TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    CREATE OBJECT lo_crypt TYPE zabaputil_cl_util_pdf_crypt EXPORTING owner = `o` permissions = zabaputil_cl_util_pdf_crypt=>cs_permission-print id = `00112233445566778899AABBCCDDEEFF`.
    lv_dict = lo_crypt->dict( ).
    temp1 = boolc( lv_dict CS `/Filter /Standard /V 4 /R 4 /Length 128 ` ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( lv_dict CS `/CFM /AESV2` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    " every bit above the twelve set, printing allowed
    temp3 = boolc( lv_dict CS `/P -3900 ` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    " O and U: 32 bytes each
    temp4 = boolc( lv_dict CP `*/O <++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++> /U <*` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD strings_of_an_object.
    " both kinds of string become hex strings of an IV and whole blocks
    DATA lo_crypt TYPE REF TO zabaputil_cl_util_pdf_crypt.
    DATA lv_text TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA lv_count TYPE i.
    DATA ls_token LIKE LINE OF lt_token.
    CREATE OBJECT lo_crypt TYPE zabaputil_cl_util_pdf_crypt EXPORTING owner = `o` permissions = 0 id = `00112233445566778899AABBCCDDEEFF`.
    lv_text = lo_crypt->encrypt_strings( num = 7
                                               val = `<< /Title (Hello) /Subject <414243> /N 5 >>` ).
    temp5 = boolc( lv_text CP `<< /Title <*> /Subject <*> /N 5 >>` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_text CS `Hello` ).
    cl_abap_unit_assert=>assert_false( temp6 ).
    temp7 = boolc( lv_text CS `<414243>` ).
    cl_abap_unit_assert=>assert_false( temp7 ).
    " an IV of 16 bytes and one block: 64 hex digits each
    lt_token = zabaputil_cl_util_pdf_reader=>tokens( lv_text ).
    lv_count = 0.
    LOOP AT lt_token INTO ls_token WHERE kind = `H`.
      cl_abap_unit_assert=>assert_equals( exp = 66 act = ls_token-len ).
      lv_count = lv_count + 1.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lv_count ).
  ENDMETHOD.

  METHOD encrypted_document.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `Hidden title` ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( `Helvetica` ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = `Hidden text` ).
    lo_pdf->set_password( user  = `u`
                          owner = `o` ).
    lv_hex = lo_pdf->render( ).
    " the dictionary is object 1, the trailer points to it; nothing is readable
    temp8 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |1 0 obj\n<< /Filter /Standard| ) ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( ` /Encrypt 1 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `%PDF-1.6` ) ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `Hidden title` ) ).
    cl_abap_unit_assert=>assert_false( temp11 ).
    temp12 = boolc( lv_hex CS lo_pdf->font( `Helvetica` )->encode( `Hidden` ) ).
    cl_abap_unit_assert=>assert_false( temp12 ).
    temp13 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( ` Tj ` ) ).
    cl_abap_unit_assert=>assert_false( temp13 ).
  ENDMETHOD.

  METHOD refused.
    " no owner password, PDF/A, a page of another file
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
        DATA lx TYPE REF TO zabaputil_cx_util_pdf_error.
        DATA temp14 TYPE xsdboolean.
    DATA lo_source TYPE REF TO zabaputil_cl_util_pdf.
        DATA temp15 TYPE xsdboolean.
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    TRY.
        lo_pdf->set_password( `` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    lo_pdf->set_pdfa( )->set_password( `o` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp14 = boolc( lx->get_text( ) CS `PDF/A` ).
        cl_abap_unit_assert=>assert_true( temp14 ).
    ENDTRY.
    " a page whose font has to be copied
    lo_source = zabaputil_cl_util_pdf=>create( ).
    lo_source->add_page( )->set_font( lo_source->font( `Helvetica` ) )->text( x   = 10
                                                                            y   = 10
                                                                            val = `x` ).
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->add_page( )->background( lo_pdf->import_page( lo_source->render( ) ) ).
    lo_pdf->set_password( `o` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp15 = boolc( lx->get_text( ) CS `another file` ).
        cl_abap_unit_assert=>assert_true( temp15 ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
