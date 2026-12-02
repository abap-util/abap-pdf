CLASS ltcl_barcode DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  " The expected modules are what an independent port of the encoder wrote,
  " and what zxing-wasm read back as the same text - for the GS1 data with
  " the symbology identifier ]C1 of GS1-128.

  PRIVATE SECTION.
    METHODS digits_in_code_c      FOR TESTING.
    METHODS text_in_code_b        FOR TESTING.
    METHODS a_blank_is_a_symbol   FOR TESTING.
    METHODS gs1_sscc              FOR TESTING.
    METHODS gs1_variable_length   FOR TESTING.
    METHODS gs1_check_digit       FOR TESTING.
    METHODS no_such_character     FOR TESTING.
    METHODS nothing_to_encode     FOR TESTING.
    METHODS no_gs1_data           FOR TESTING.
    METHODS unknown_identifier    FOR TESTING.
    METHODS bars_drawn            FOR TESTING.

ENDCLASS.


CLASS ltcl_barcode IMPLEMENTATION.

  METHOD digits_in_code_c.
    " start C, 47, 11, check character, stop: 4 x 11 + 13 modules
    cl_abap_unit_assert=>assert_equals(
        exp = `110100111001000111011011000100100100110100001100011101011`
        act = zabaputil_cl_util_pdf_barcode=>code128( `4711` ) ).
  ENDMETHOD.

  METHOD text_in_code_b.
    cl_abap_unit_assert=>assert_equals(
        exp = `1101001000010100011000100010110001000100011010011011100100111001101100111001011001011100101100001001100011101011`
        act = zabaputil_cl_util_pdf_barcode=>code128( `ABC-123` ) ).
  ENDMETHOD.

  METHOD a_blank_is_a_symbol.
    cl_abap_unit_assert=>assert_equals(
        exp = `11010010000101000110001101100110010011100110100111100101100011101011`
        act = zabaputil_cl_util_pdf_barcode=>code128( `A 1` ) ).
  ENDMETHOD.

  METHOD gs1_sscc.
    " start C, FNC1, 00 and the 18 digits of the SSCC in pairs
    cl_abap_unit_assert=>assert_equals(
        exp = `110100111001111010111011011001100100010110001100110110011101101110101110110001101100110011011001100110110011001101100110011001110010100110000101100011101011`
        act = zabaputil_cl_util_pdf_barcode=>code128( `(00)340123450000000018` ) ).
  ENDMETHOD.

  METHOD gs1_variable_length.
    " (37) has a value of its own length: FNC1 behind it, none behind the
    " fixed (02) and none at the end
    cl_abap_unit_assert=>assert_equals(
        exp = `11010011100111101011101100110011010010001100110011011001110110111010111011000110110011001101100110011001001000100011010001` &&
              `11010011001111010111011001000100101111011101000110111010001110110110111000101100100111011001110010110000100101100011101011`
        act = zabaputil_cl_util_pdf_barcode=>code128( `(02)04012345000009(37)24(10)LOT42` ) ).
  ENDMETHOD.

  METHOD gs1_check_digit.
    " a key one digit short is the key with its check digit; a full one -
    " the SSCC of gs1_sscc, whose last digit is not its check digit - is
    " encoded as it is
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_pdf_barcode=>code128( `(00)340123450000000017` )
        act = zabaputil_cl_util_pdf_barcode=>code128( `(00)34012345000000001` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_pdf_barcode=>code128( `(02)04012345000009(37)24(10)LOT42` )
        act = zabaputil_cl_util_pdf_barcode=>code128( `(02)0401234500000(37)24(10)LOT42` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `(00)340123450000000017(37)24`
        act = zabaputil_cl_util_pdf_barcode=>gs1_text( `(00)34012345000000001(37)24` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `(00)340123450000000018`
        act = zabaputil_cl_util_pdf_barcode=>gs1_text( `(00)340123450000000018` ) ).
  ENDMETHOD.

  METHOD no_such_character.
        DATA lx_error TYPE REF TO zabaputil_cx_util_pdf_error.
    TRY.
        zabaputil_cl_util_pdf_barcode=>code128( |A{ cl_abap_char_utilities=>horizontal_tab }B| ).
        cl_abap_unit_assert=>fail( `a tab is no character of Code 128 B` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*position 2*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD nothing_to_encode.
    TRY.
        zabaputil_cl_util_pdf_barcode=>code128( `` ).
        cl_abap_unit_assert=>fail( `an empty text has no symbol` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD no_gs1_data.
    TRY.
        zabaputil_cl_util_pdf_barcode=>code128( `(AB)12` ).
        cl_abap_unit_assert=>fail( `an identifier is a number` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD unknown_identifier.
        DATA lx_error TYPE REF TO zabaputil_cx_util_pdf_error.
    " which identifiers there are is what the GS1 utilities of the context
    " know - 23 is none
    TRY.
        zabaputil_cl_util_pdf_barcode=>code128( `(23)12345` ).
        cl_abap_unit_assert=>fail( `23 is no application identifier` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*(23)*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD bars_drawn.
    " 4711: one filled rectangle per bar - start C has three, every symbol
    " three, the stop four: 3 + 3 + 3 + 3 + 4 = 16
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_content TYPE string.
    CREATE OBJECT lo_page TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    zabaputil_cl_util_pdf_barcode=>draw( page    = lo_page
                                    modules = zabaputil_cl_util_pdf_barcode=>code128( `4711` )
                                    x       = 10
                                    y       = 20
                                    w       = 57
                                    h       = 30 ).
    lv_content = lo_page->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    " the first bar: two modules of 1 at the left edge, 30 high
    cl_abap_unit_assert=>assert_char_cp( exp = `10 50 2 30 re f*`
                                         act = lv_content ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_symbols DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " EAN-13, QR, Data Matrix. The expected modules were checked out of
    " band: EAN-13 against python-barcode, every symbol read back with
    " zxing-cpp - the QR codes and Data Matrices without one corrected
    " codeword

    METHODS ean13_modules           FOR TESTING.
    METHODS ean13_check_digit       FOR TESTING.
    METHODS qr_version_1            FOR TESTING.
    METHODS qr_sizes                FOR TESTING.
    METHODS qr_refused              FOR TESTING.
    METHODS datamatrix_ascii        FOR TESTING.
    METHODS datamatrix_digits       FOR TESTING.
    METHODS datamatrix_sizes        FOR TESTING.
    METHODS modules_by_type         FOR TESTING.
    METHODS draw_runs               FOR TESTING.

ENDCLASS.

CLASS ltcl_symbols IMPLEMENTATION.

  METHOD ean13_modules.
    DATA lv_exp TYPE string.
    lv_exp = `101000110101001110101111011110100010010110011010101000010100001010000101110100100001011001` &&
             `10101`.
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_pdf_barcode=>ean13( `400638133393` ) ).
    " with its check digit: the same
    cl_abap_unit_assert=>assert_equals( exp = lv_exp
                                        act = zabaputil_cl_util_pdf_barcode=>ean13( `4006381333931` ) ).
  ENDMETHOD.

  METHOD ean13_check_digit.
        DATA lx TYPE REF TO zabaputil_cx_util_pdf_error.
        DATA temp1 TYPE xsdboolean.
    TRY.
        zabaputil_cl_util_pdf_barcode=>ean13( `4006381333932` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp1 = boolc( lx->get_text( ) CS `is 1` ).
        cl_abap_unit_assert=>assert_true( temp1 ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_pdf_barcode=>ean13( `12345` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD qr_version_1.
    " HELLO WORLD in byte mode, error correction M, mask 0
    DATA temp1 TYPE string_table.
    CLEAR temp1.
    INSERT `111111100110101111111` INTO TABLE temp1.
    INSERT `100000101100101000001` INTO TABLE temp1.
    INSERT `101110100000101011101` INTO TABLE temp1.
    INSERT `101110100011001011101` INTO TABLE temp1.
    INSERT `101110101100101011101` INTO TABLE temp1.
    INSERT `100000100100101000001` INTO TABLE temp1.
    INSERT `111111101010101111111` INTO TABLE temp1.
    INSERT `000000000011100000000` INTO TABLE temp1.
    INSERT `101010100101000010010` INTO TABLE temp1.
    INSERT `101001000110001100010` INTO TABLE temp1.
    INSERT `100010111110110111111` INTO TABLE temp1.
    INSERT `101100011110000010010` INTO TABLE temp1.
    INSERT `101100111000111110100` INTO TABLE temp1.
    INSERT `000000001111010000110` INTO TABLE temp1.
    INSERT `111111100011000110111` INTO TABLE temp1.
    INSERT `100000100111100100001` INTO TABLE temp1.
    INSERT `101110101111001010100` INTO TABLE temp1.
    INSERT `101110100001001110110` INTO TABLE temp1.
    INSERT `101110101010101010101` INTO TABLE temp1.
    INSERT `100000100011000010010` INTO TABLE temp1.
    INSERT `111111101101101100111` INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = temp1
        act = zabaputil_cl_util_pdf_barcode=>qr( val  = `HELLO WORLD`
                                            ecc  = `M`
                                            mask = 0 ) ).
  ENDMETHOD.

  METHOD qr_sizes.
    DATA lv_text TYPE string.
    " the smallest version: 21 + 4 modules per version
    cl_abap_unit_assert=>assert_equals( exp = 21 act = lines( zabaputil_cl_util_pdf_barcode=>qr( `abc` ) ) ).
    lv_text = repeat( val = `x`
                      occ = 300 ).
    cl_abap_unit_assert=>assert_equals( exp = 69
                                        act = lines( zabaputil_cl_util_pdf_barcode=>qr( val = lv_text
                                                                                   ecc = `M` ) ) ).
    " a higher error correction needs more room
    cl_abap_unit_assert=>assert_equals( exp = 25
                                        act = lines( zabaputil_cl_util_pdf_barcode=>qr( val = `HELLO WORLD`
                                                                                   ecc = `H` ) ) ).
  ENDMETHOD.

  METHOD qr_refused.
    TRY.
        zabaputil_cl_util_pdf_barcode=>qr( val = `x`
                                      ecc = `X` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_pdf_barcode=>qr( val = repeat( val = `x`
                                                    occ = 3000 )
                                      ecc = `H` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD datamatrix_ascii.
    DATA temp3 TYPE string_table.
    CLEAR temp3.
    INSERT `1010101010` INTO TABLE temp3.
    INSERT `1101100011` INTO TABLE temp3.
    INSERT `1000110100` INTO TABLE temp3.
    INSERT `1001101011` INTO TABLE temp3.
    INSERT `1001010000` INTO TABLE temp3.
    INSERT `1001001011` INTO TABLE temp3.
    INSERT `1101001100` INTO TABLE temp3.
    INSERT `1100111101` INTO TABLE temp3.
    INSERT `1100001000` INTO TABLE temp3.
    INSERT `1111111111` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals(
        exp = temp3
        act = zabaputil_cl_util_pdf_barcode=>datamatrix( `A` ) ).
  ENDMETHOD.

  METHOD datamatrix_digits.
    " two digits a codeword: three codewords, the smallest size
    DATA temp5 TYPE string_table.
    CLEAR temp5.
    INSERT `1010101010` INTO TABLE temp5.
    INSERT `1100101101` INTO TABLE temp5.
    INSERT `1100000100` INTO TABLE temp5.
    INSERT `1100011101` INTO TABLE temp5.
    INSERT `1100001000` INTO TABLE temp5.
    INSERT `1000001111` INTO TABLE temp5.
    INSERT `1110110000` INTO TABLE temp5.
    INSERT `1111011001` INTO TABLE temp5.
    INSERT `1001110100` INTO TABLE temp5.
    INSERT `1111111111` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals(
        exp = temp5
        act = zabaputil_cl_util_pdf_barcode=>datamatrix( `123456` ) ).
  ENDMETHOD.

  METHOD datamatrix_sizes.
    " 40 characters need 40 codewords: 26 x 26 has 44; 500 need 88 x 88
    cl_abap_unit_assert=>assert_equals( exp = 26
                                        act = lines( zabaputil_cl_util_pdf_barcode=>datamatrix( repeat( val = `x`
                                                                                                    occ = 40 ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 88
                                        act = lines( zabaputil_cl_util_pdf_barcode=>datamatrix( repeat( val = `q`
                                                                                                    occ = 500 ) ) ) ).
  ENDMETHOD.

  METHOD modules_by_type.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( zabaputil_cl_util_pdf_barcode=>modules( type = `code128`
                                                                                        val  = `x` ) ) ).
    TRY.
        zabaputil_cl_util_pdf_barcode=>modules( type = `PDF417`
                                           val  = `x` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD draw_runs.
    " 95 modules over 95 points: a bar of three modules is one rectangle
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_content TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    CREATE OBJECT lo_page TYPE zabaputil_cl_util_pdf_page EXPORTING width = 600 height = 800 scale = 1.
    zabaputil_cl_util_pdf_barcode=>draw_symbol( page = lo_page
                                           type = zabaputil_cl_util_pdf_barcode=>cs_type-ean13
                                           val  = `400638133393`
                                           x    = 10
                                           y    = 10
                                           w    = 95
                                           h    = 30 ).
    lv_content = lo_page->content( ).
    " the start guard: a bar at 10, one at 12; black inside its own state
    temp2 = boolc( lv_content CP |q\n0 0 0 rg\n10 760 1 30 re f\n12 760 1 30 re f*| ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( lv_content CP |*re f\nQ| ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    " 30 bars in an EAN-13
    cl_abap_unit_assert=>assert_equals( exp = 30 act = count( val = lv_content sub = `re f` ) ).
  ENDMETHOD.

ENDCLASS.
