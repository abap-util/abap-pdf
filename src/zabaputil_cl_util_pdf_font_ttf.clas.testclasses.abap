CLASS ltcl_font_ttf DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS name_from_table         FOR TESTING.
    METHODS glyph_format_4          FOR TESTING.
    METHODS glyph_format_12         FOR TESTING.
    METHODS encode_glyphs           FOR TESTING.
    METHODS encode_missing          FOR TESTING.
    METHODS width_of_text           FOR TESTING.
    METHODS ascent_descent          FOR TESTING.
    METHODS write_objects           FOR TESTING.
    METHODS write_used_glyphs_only  FOR TESTING.
    METHODS write_astral            FOR TESTING.
    METHODS subset_used_glyphs      FOR TESTING.
    METHODS subset_name_and_file    FOR TESTING.
    METHODS fallback_of_std_font    FOR TESTING.
    METHODS missing_characters      FOR TESTING.
    METHODS pdfa_document           FOR TESTING.
    METHODS pdfa_refused            FOR TESTING.
    METHODS not_a_font              FOR TESTING.
    METHODS postscript_outlines     FOR TESTING.
    METHODS collection              FOR TESTING.
    METHODS collection_font         FOR TESTING.
    METHODS truncated               FOR TESTING.

    " two fonts built by hand for this test, 1000 units per em, ascender
    " 800, descender -200: the missing glyph (500 wide), A (600), B (700)
    " - the second one with U+1F600 (800) and a format 12 character map
    METHODS font_format_4
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS font_format_12
      RETURNING
        VALUE(result) TYPE xstring.

    METHODS font
      IMPORTING
        content       TYPE xstring
        subset        TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_if_util_pdf_font.

    METHODS rendered
      IMPORTING
        font          TYPE REF TO zabaputil_if_util_pdf_font
      RETURNING
        VALUE(result) TYPE string.

    METHODS num
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_font_ttf IMPLEMENTATION.

  METHOD font_format_4.

    DATA lv_hex TYPE string.

    lv_hex = `00010000000A0080000300204F532F32652660B7000000AC00000060636D6170000C00740000010C0000002C676C79660A09` &&
             `0940000001380000004468656164620C43A10000017C00000036686865610610028E000001B400000024686D747807080096` &&
             `000001D80000000C6C6F636100110022000001E4000000086D61787000050005000001EC000000206E616D65062715D20000` &&
             `020C0000006E706F7374FF9F00320000027C0000002000020258019000050000028A02BC0000008C028A02BC000001E00032` &&
             `00FA00000000000000000000000000000001000000000000000000000000544553540040004100420320FF38005A032000C8` &&
             `000000010000000001F402BC00000020000100000001000300010000000C00040020000000040002000000020042FFFF0000` &&
             `0041FFFFFFC0000100000000000100320000022602BC00030000010101010032000001F40000000002BC0000FD4400010032` &&
             `0000028A02BC00030000010101010032000002580000000002BC0000FD440001000000010000DD210C395F0F3CF5000B03E8` &&
             `000000000000000000000000000000000032000002BC02BC000000080002000000000000000100000320FF38000003200032` &&
             `003202BC00010000000000000000000000000000000301F400320258003202BC003200000000001100220001000000030004` &&
             `0001000000000001000000000000000000000000000000000000000400360003000104090001000800000003000104090002` &&
             `000E000800030001040900040012001600030001040900060010002800540065007300740052006500670075006C00610072` &&
             `005400650073007400200046006F006E007400540065007300740046006F006E007400000003000000000000FF9C00320000` &&
             `000000000000000000000000000000000000`.
    result = lv_hex.

  ENDMETHOD.

  METHOD font_format_12.

    DATA lv_hex TYPE string.

    lv_hex = `00010000000A0080000300204F532F32652660B7000000AC00000060636D6170001EED6C0000010C0000005C676C79660DC7` &&
             `1084000001680000006668656164620C43A1000001D000000036686865610610028F0000020800000024686D74780A2800C8` &&
             `0000022C000000106C6F6361004400220000023C0000000A6D6178700006000500000248000000206E616D65062715D20000` &&
             `02680000006E706F7374FF9F0032000002D80000002000020258019000050000028A02BC0000008C028A02BC000001E00032` &&
             `00FA00000000000000000000000000000001000000000000000000000000544553540040004100420320FF38005A032000C8` &&
             `000000010000000001F402BC0000002000010000000200030001000000140003000A00000034000400200000000400020000` &&
             `00020042FFFF00000041FFFFFFC0000100000000000C00000000002800000000000000020000004100000042000000010001` &&
             `F6000001F60000000003000100320000022602BC00030000010101010032000001F40000000002BC0000FD44000100320000` &&
             `028A02BC00030000010101010032000002580000000002BC0000FD4400010064006402BC0258000300000101010100640000` &&
             `02580000006401F40000FE0C00000001000000010000CED7206B5F0F3CF5000B03E800000000000000000000000000000000` &&
             `0032000002BC02BC000000080002000000000000000100000320FF38000003200032003202BC000100000000000000000000` &&
             `00000000000401F400320258003202BC00320320003200000000001100220033000000010000000400040001000000000001` &&
             `000000000000000000000000000000000000000400360003000104090001000800000003000104090002000E000800030001` &&
             `040900040012001600030001040900060010002800540065007300740052006500670075006C006100720054006500730074` &&
             `00200046006F006E007400540065007300740046006F006E007400000003000000000000FF9C003200000000000000000000` &&
             `00000000000000000000`.
    result = lv_hex.

  ENDMETHOD.

  METHOD font.
    CREATE OBJECT result TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = content resource = `F1` subset = subset.
  ENDMETHOD.

  METHOD rendered.
    " the file with the objects of the font, not deflated, in hex
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    CREATE OBJECT lo_writer TYPE zabaputil_cl_util_pdf_writer EXPORTING COMPRESS = abap_false.
    result = lo_writer->render( font->write( lo_writer ) ).
  ENDMETHOD.

  METHOD num.
    result = zabaputil_cl_util_pdf_writer=>num( val ).
  ENDMETHOD.

  METHOD name_from_table.
    DATA lo_font TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    CREATE OBJECT lo_font TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = font_format_4( ) resource = `F3`.
    cl_abap_unit_assert=>assert_equals( exp = `TestFont` act = lo_font->name( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F3` act = lo_font->zabaputil_if_util_pdf_font~resource( ) ).
  ENDMETHOD.

  METHOD glyph_format_4.
    DATA lo_font TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    CREATE OBJECT lo_font TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = font_format_4( ) resource = `F1`.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_font->glyph( 65 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_font->glyph( 66 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 64 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 67 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 8364 ) ).
    " outside the Basic Multilingual Plane a format 4 map has nothing
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 128512 ) ).
  ENDMETHOD.

  METHOD glyph_format_12.
    DATA lo_font TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    CREATE OBJECT lo_font TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = font_format_12( ) resource = `F1`.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_font->glyph( 65 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_font->glyph( 66 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_font->glyph( 128512 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 67 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 128513 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_font->glyph( 32 ) ).
  ENDMETHOD.

  METHOD encode_glyphs.
    cl_abap_unit_assert=>assert_equals( exp = `<000100020001>` act = font( font_format_4( ) )->encode( `ABA` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<>` act = font( font_format_4( ) )->encode( `` ) ).
  ENDMETHOD.

  METHOD encode_missing.
    " a character the font does not have is the missing glyph, number 0
    cl_abap_unit_assert=>assert_equals( exp = `<000100000002>` act = font( font_format_4( ) )->encode( `AxB` ) ).
  ENDMETHOD.

  METHOD width_of_text.
    DATA temp1 TYPE xstring.
    DATA lv_text TYPE string.
    " A 600 + B 700, and 500 for the missing glyph
    cl_abap_unit_assert=>assert_equals( exp = `13`
                                        act = num( font( font_format_4( ) )->width( val  = `AB`
                                                                                    size = 10 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `11`
                                        act = num( font( font_format_4( ) )->width( val  = `Ax`
                                                                                    size = 10 ) ) ).
    temp1 = `F09F9880`.
    lv_text = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( temp1 ).
    cl_abap_unit_assert=>assert_equals( exp = `8`
                                        act = num( font( font_format_12( ) )->width( val  = lv_text
                                                                                     size = 10 ) ) ).
  ENDMETHOD.

  METHOD ascent_descent.
    cl_abap_unit_assert=>assert_equals( exp = `8` act = num( font( font_format_4( ) )->ascent( 10 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2` act = num( font( font_format_4( ) )->descent( 10 ) ) ).
  ENDMETHOD.

  METHOD write_objects.
    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA lv_file TYPE string.
    DATA temp6 TYPE xsdboolean.
    lo_font = font( font_format_4( ) ).
    lo_font->encode( `AB` ).
    lv_hex = rendered( lo_font ).

    " the file, its descriptor, the font of the glyphs, the map back to
    " Unicode and the composite font - the last one is the font dictionary
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( |1 0 obj\n<< /Length1 668 /Length 668 >>\nstream\n| ).
    temp1 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex(
        `<< /Type /FontDescriptor /FontName /TestFont /Flags 4 /FontBBox [50 0 700 700] ` &&
        `/ItalicAngle 0 /Ascent 800 /Descent -200 /CapHeight 700 /StemV 80 /FontFile2 1 0 R >>` ).
    temp2 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex(
        `/FontDescriptor 2 0 R /DW 1000 /W [ 1 [600] 2 [700] ] /CIDToGIDMap /Identity >>` ).
    temp3 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( |2 beginbfchar\n<0001> <0041>\n<0002> <0042>\nendbfchar\n| ).
    temp4 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex(
        |5 0 obj\n<< /Type /Font /Subtype /Type0 /BaseFont /TestFont /Encoding /Identity-H | &&
        |/DescendantFonts [3 0 R] /ToUnicode 4 0 R >>| ).
    temp5 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    " the font file itself is in the PDF, byte for byte
    lv_file = font_format_4( ).
    temp6 = boolc( lv_hex CS lv_file ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.

  METHOD write_used_glyphs_only.
    " B twice, a missing character and no A: one width for B, one for
    " the missing glyph - and the missing glyph maps to no character
    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    lo_font = font( font_format_4( ) ).
    lo_font->encode( `BxB` ).
    lv_hex = rendered( lo_font ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( `/W [ 0 [500] 2 [700] ]` ).
    temp7 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( |1 beginbfchar\n<0002> <0042>\nendbfchar\n| ).
    temp8 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp8 ).
  ENDMETHOD.

  METHOD write_astral.
    DATA temp2 TYPE xstring.
    DATA lv_text TYPE string.
    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    temp2 = `F09F9880`.
    lv_text = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( temp2 ).
    lo_font = font( font_format_12( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<0003>` act = lo_font->encode( lv_text ) ).
    lv_hex = rendered( lo_font ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( |<0003> <D83DDE00>\n| ).
    temp9 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    lv_expect = zabaputil_cl_util_pdf_writer=>hex( `/W [ 3 [800] ]` ).
    temp10 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD subset_used_glyphs.
    " A only: the missing glyph and A are kept, B is empty - and the file
    " is a font that reads as the original did
    DATA lo_ttf TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    DATA lv_file TYPE xstring.
    DATA temp11 TYPE xsdboolean.
    DATA lo_again TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    DATA temp12 TYPE xsdboolean.
    lo_ttf ?= font( content = font_format_4( )
                    subset  = abap_true ).
    lo_ttf->zabaputil_if_util_pdf_font~encode( `A` ).
    lv_file = lo_ttf->file( ).
    temp11 = boolc( xstrlen( lv_file ) < xstrlen( font_format_4( ) ) ).
    cl_abap_unit_assert=>assert_true( temp11 ).

    CREATE OBJECT lo_again TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = lv_file resource = `F2`.
    cl_abap_unit_assert=>assert_equals( exp = `TestFont` act = lo_again->name( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_again->glyph( 65 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_again->glyph( 66 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `6`
                                        act = num( lo_again->zabaputil_if_util_pdf_font~width( val  = `A`
                                                                                          size = 10 ) ) ).
    " B has its glyph number still, but nothing to draw: its subset is
    " the one of A without B
    lo_ttf ?= font( content = font_format_4( )
                    subset  = abap_true ).
    lo_ttf->zabaputil_if_util_pdf_font~encode( `AB` ).
    temp12 = boolc( xstrlen( lo_ttf->file( ) ) > xstrlen( lv_file ) ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    " the 4-byte aligned tables: the file is a multiple of four
    cl_abap_unit_assert=>assert_equals( exp = 0 act = xstrlen( lv_file ) MOD 4 ).
  ENDMETHOD.

  METHOD subset_name_and_file.
    " a subset has a name of its own: six capitals, a plus, the name
    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lv_hex TYPE string.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA lo_ttf TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    lo_font = font( content = font_format_4( )
                          subset  = abap_true ).
    lo_font->encode( `A` ).
    lv_hex = rendered( lo_font ).
    temp13 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `+TestFont /Encoding /Identity-H` ) ).
    cl_abap_unit_assert=>assert_true(
        temp13 ).
    temp14 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/BaseFont /TestFont` ) ).
    cl_abap_unit_assert=>assert_false(
        temp14 ).
    " without subsetting the file is embedded as it is
    lo_ttf ?= font( font_format_4( ) ).
    cl_abap_unit_assert=>assert_equals( exp = font_format_4( ) act = lo_ttf->file( ) ).
  ENDMETHOD.

  METHOD fallback_of_std_font.
    " Helvetica has no U+1F600: it is written in the embedded font, between
    " the pieces Helvetica writes
    DATA temp3 TYPE xstring.
    DATA lv_smiley TYPE string.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_ttf TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lo_helvetica TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_content TYPE string.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    temp3 = `F09F9880`.
    lv_smiley = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( temp3 ).
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_ttf = lo_pdf->font_ttf( font_format_12( ) ).
    lo_helvetica = lo_pdf->font( `Helvetica` ).
    lo_pdf->set_fallback_font( lo_ttf ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( font = lo_helvetica
                       size = 10 ).
    lo_page->text( x   = 100
                   y   = 100
                   val = |A{ lv_smiley }B| ).
    lv_content = lo_page->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = count( val = lv_content sub = `BT ` ) ).
    temp15 = boolc( lv_content CS `BT /F2 10 Tf 100 741.89 Td <41> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    " A is 6.67 wide in Helvetica, the smiley 8 in the test font
    temp16 = boolc( lv_content CS `BT /F1 10 Tf 106.67 741.89 Td <0003> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    temp17 = boolc( lv_content CS `BT /F2 10 Tf 114.67 741.89 Td <42> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    cl_abap_unit_assert=>assert_equals( exp = `21.34`
                                        act = num( lo_helvetica->width( val  = |A{ lv_smiley }B|
                                                                        size = 10 ) ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->missing_chars( ) ).
  ENDMETHOD.

  METHOD missing_characters.
    " a question mark of a standard font, the missing glyph of an
    " embedded one - each character once
    DATA temp4 TYPE xstring.
    DATA lv_omega TYPE string.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA temp5 TYPE string_table.
    temp4 = `CEA9`.
    lv_omega = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( temp4 ).
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( `Helvetica` ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = |{ lv_omega }€{ lv_omega }| ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) ).
    lo_page->text( x   = 10
                   y   = 20
                   val = `AZ` ).
    CLEAR temp5.
    INSERT lv_omega INTO TABLE temp5.
    INSERT `Z` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = lo_pdf->missing_chars( ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_omega
                                        act = zabaputil_cl_util_pdf_font_std=>char( 937 ) ).
  ENDMETHOD.

  METHOD pdfa_document.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_pdfa( )->set_info( title = `T & C` ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = `AB` ).
    lo_page->link( x   = 10
                   y   = 10
                   w   = 10
                   h   = 10
                   url = `https://example.com` ).
    lv_hex = lo_pdf->render( ).
    " PDF 1.7, an identifier, metadata and an output intent with its profile
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_writer=>hex( `%PDF-1.7` )
                                        act = substring( val = lv_hex
                                                         len = 16 ) ).
    temp18 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( ` /ID [<` ) ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    temp19 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Type /Metadata /Subtype /XML` ) ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    temp20 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<< /Type /OutputIntent /S /GTS_PDFA1 /OutputConditionIdentifier (sRGB IEC61966-2.1)` ) ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    temp21 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance>` ) ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    " the title in the metadata as in the info dictionary, escaped
    temp22 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<rdf:li xml:lang="x-default">T &amp; C</rdf:li>` ) ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    temp23 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdf:Producer>abap-util</pdf:Producer>` ) ).
    cl_abap_unit_assert=>assert_true( temp23 ).
    temp24 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( ` /CreationDate (D:` ) ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    " a link is printed
    temp25 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Subtype /Link /F 4 ` ) ).
    cl_abap_unit_assert=>assert_true( temp25 ).
  ENDMETHOD.

  METHOD pdfa_refused.
    " a standard font is not embedded
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
        DATA lx TYPE REF TO zabaputil_cx_util_pdf_error.
        DATA temp26 TYPE xsdboolean.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
        DATA temp27 TYPE xsdboolean.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
        DATA temp28 TYPE xsdboolean.
    DATA temp7 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp8 LIKE LINE OF temp7.
    DATA lv_hex TYPE string.
    DATA temp29 TYPE xsdboolean.
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->set_pdfa( ).
    lo_pdf->add_page( )->set_font( lo_pdf->font( `Helvetica` ) ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp26 = boolc( lx->get_text( ) CS `Helvetica` ).
        cl_abap_unit_assert=>assert_true( temp26 ).
    ENDTRY.
    " the missing glyph is not shown
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->set_pdfa( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = `AZ` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp27 = boolc( lx->get_text( ) CS `no glyph for Z` ).
        cl_abap_unit_assert=>assert_true( temp27 ).
    ENDTRY.
    " a PDF/A form needs a font to embed
    ls_form = zabaputil_cl_util_pdf_form=>new_form( ).
    ls_form-pdfa = abap_true.
    TRY.
        zabaputil_cl_util_pdf_form=>build( ls_form ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp28 = boolc( lx->get_text( ) CS `fallback_font` ).
        cl_abap_unit_assert=>assert_true( temp28 ).
    ENDTRY.
    " with it, no standard font is asked for
    ls_form-fallback_font = font_format_4( ).
    CLEAR temp7.
    temp8-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp8-text = `AB`.
    INSERT temp8 INTO TABLE temp7.
    ls_form-t_element = temp7.
    lv_hex = zabaputil_cl_util_pdf_form=>render( ls_form ).
    temp29 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `pdfaid:part` ) ).
    cl_abap_unit_assert=>assert_true( temp29 ).
  ENDMETHOD.

  METHOD not_a_font.
        DATA temp9 TYPE xstring.
        DATA temp10 TYPE xstring.
    TRY.
        temp9 = `255044462D312E340A25E2E3CFD30A00`.
        font( temp9 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        temp10 = `0001`.
        font( temp10 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD postscript_outlines.
    " OTTO: an OpenType font with CFF outlines - here the test font under
    " that name. It is embedded whole, as an OpenType font program
    DATA lv_hex TYPE string.
    DATA lv_otf TYPE xstring.
    DATA lo_ttf TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    DATA lv_rendered TYPE string.
    DATA temp30 TYPE xsdboolean.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    DATA temp33 TYPE xsdboolean.
    lv_hex = font_format_4( ).
    lv_hex = `4F54544F` && substring( val = lv_hex
                                      off = 8 ).
    lv_otf = lv_hex.
    lo_ttf ?= font( content = lv_otf
                    subset  = abap_true ).
    lo_ttf->zabaputil_if_util_pdf_font~encode( `A` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_otf act = lo_ttf->file( ) ).
    lv_rendered = rendered( lo_ttf ).
    temp30 = boolc( lv_rendered CS zabaputil_cl_util_pdf_writer=>hex( `<< /Subtype /OpenType /Length` ) ).
    cl_abap_unit_assert=>assert_true(
        temp30 ).
    temp31 = boolc( lv_rendered CS zabaputil_cl_util_pdf_writer=>hex( `/StemV 80 /FontFile3 1 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true(
        temp31 ).
    temp32 = boolc( lv_rendered CS zabaputil_cl_util_pdf_writer=>hex( `/Subtype /CIDFontType0 /BaseFont /TestFont ` ) ).
    cl_abap_unit_assert=>assert_true(
        temp32 ).
    temp33 = boolc( lv_rendered CS zabaputil_cl_util_pdf_writer=>hex( `CIDToGIDMap` ) ).
    cl_abap_unit_assert=>assert_false(
        temp33 ).
  ENDMETHOD.

  METHOD collection_font.
    " a collection of one font: the header, then the font, every table
    " offset 16 bytes further
    DATA lv_font TYPE string.
    DATA lv_x4   TYPE x LENGTH 4.
    DATA lv_off  TYPE i.
    DATA lv_value TYPE i.
    DATA lv_tables TYPE i.
    DATA lv_ttc TYPE xstring.
    DATA lo_ttf TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    DATA lv_file TYPE xstring.
    DATA temp11 TYPE string.
    DATA lo_again TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
    DATA lo_none TYPE REF TO zabaputil_cl_util_pdf_font_ttf.
        DATA lx TYPE REF TO zabaputil_cx_util_pdf_error.
        DATA temp34 TYPE xsdboolean.
    lv_font = font_format_4( ).
    lv_tables = 10.
    DO lv_tables TIMES.
      lv_off = ( 12 + ( sy-index - 1 ) * 16 + 8 ) * 2.
      lv_x4 = substring( val = lv_font
                         off = lv_off
                         len = 8 ).
      lv_value = lv_x4.
      lv_value = lv_value + 16.
      lv_x4 = lv_value.
      lv_font = substring( val = lv_font
                           len = lv_off ) && lv_x4 && substring( val = lv_font
                                                                 off = lv_off + 8 ).
    ENDDO.
    lv_ttc = `7474636600010000` && `00000001` && `00000010` && lv_font.

    lo_ttf ?= font( lv_ttc ).
    cl_abap_unit_assert=>assert_equals( exp = `TestFont` act = lo_ttf->name( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_ttf->glyph( 66 ) ).
    " embedded: a TrueType file of its own, also without subsetting
    lv_file = lo_ttf->file( ).
    temp11 = lv_file(4).
    cl_abap_unit_assert=>assert_equals( exp = `00010000` act = temp11 ).
    CREATE OBJECT lo_again TYPE zabaputil_cl_util_pdf_font_ttf EXPORTING content = lv_file resource = `F2`.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_again->glyph( 65 ) ).

    " a font the collection does not have
    TRY.
        CREATE OBJECT lo_none EXPORTING content = lv_ttc resource = `F1` index = 1.
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx.
        temp34 = boolc( lx->get_text( ) CS `no font 1` ).
        cl_abap_unit_assert=>assert_true( temp34 ).
    ENDTRY.
  ENDMETHOD.

  METHOD collection.
        DATA temp12 TYPE xstring.
    TRY.
        temp12 = `74746366000200000000000200000014`.
        font( temp12 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD truncated.
    " the directory is there, the tables behind it are not
    DATA lv_font TYPE xstring.
    DATA lv_head TYPE xstring.
    lv_font = font_format_4( ).
    lv_head = lv_font(200).
    TRY.
        font( lv_head ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
