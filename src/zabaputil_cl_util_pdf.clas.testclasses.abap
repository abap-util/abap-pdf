"! A signer for the tests: it keeps what it was given, and returns what it was told to
CLASS lcl_signer DEFINITION FINAL.

  PUBLIC SECTION.

    INTERFACES zabaputil_if_util_pdf_signer.

    DATA mv_data      TYPE xstring.
    DATA mv_signature TYPE xstring.

ENDCLASS.

CLASS lcl_signer IMPLEMENTATION.

  METHOD zabaputil_if_util_pdf_signer~sign.
    mv_data = data.
    result = mv_signature.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_pdf DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS unit_invalid            FOR TESTING.
    METHODS format_invalid          FOR TESTING.
    METHODS scale_of_units          FOR TESTING.
    METHODS page_default            FOR TESTING.
    METHODS page_formats            FOR TESTING.
    METHODS page_turned             FOR TESTING.
    METHODS page_custom_size        FOR TESTING.
    METHODS page_by_number          FOR TESTING.
    METHODS font_once_per_name      FOR TESTING.
    METHODS font_unknown            FOR TESTING.
    METHODS resources_numbered      FOR TESTING.
    METHODS render_structure        FOR TESTING.
    METHODS render_content          FOR TESTING.
    METHODS render_info             FOR TESTING.
    METHODS render_without_page     FOR TESTING.
    METHODS render_twice            FOR TESTING.
    METHODS render_link             FOR TESTING.
    METHODS render_all_resources    FOR TESTING.
    METHODS render_deflated         FOR TESTING.
    METHODS bookmarks_outline       FOR TESTING.
    METHODS link_to_page            FOR TESTING.
    METHODS attachments             FOR TESTING.
    METHODS invoice                 FOR TESTING.
    METHODS form_fields             FOR TESTING.
    METHODS signature_in_its_room   FOR TESTING.
    METHODS signature_field         FOR TESTING.
    METHODS signature_refused       FOR TESTING.
    METHODS signature_tagged        FOR TESTING.
    METHODS pdfua_rendered_twice    FOR TESTING.
    METHODS language_in_catalog     FOR TESTING.
    METHODS pdfua_tagged_file       FOR TESTING.
    METHODS pdfua_links             FOR TESTING.
    METHODS pdfua_needs             FOR TESTING.
    METHODS pdfua_with_pdfa         FOR TESTING.

    " a font and an image made for the tests of their classes
    METHODS font_format_4
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_rgb
      RETURNING
        VALUE(result) TYPE xstring.

    "! The file in hex holds this ASCII text
    METHODS has
      IMPORTING
        file          TYPE xstring
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Every entry of the cross-reference table points at the object it
    "! numbers, and startxref at the table
    METHODS check_xref
      IMPORTING
        file TYPE xstring.

    METHODS num
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_pdf IMPLEMENTATION.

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

  METHOD image_rgb.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD has.

    DATA lv_hex TYPE string.

    lv_hex = file.
    result = xsdbool( find( val = lv_hex
                            sub = zabaputil_cl_util_pdf_writer=>hex( text ) ) >= 0 ).

  ENDMETHOD.

  METHOD check_xref.

    DATA lv_hex    TYPE string.
    DATA lv_tail   TYPE string.
    DATA lv_x      TYPE xstring.
    DATA lv_count  TYPE i.
    DATA lv_offset TYPE i.
    DATA lv_id     TYPE i.
    DATA lv_expect TYPE string.

    lv_hex = file.
    DATA(lv_pos) = find( val = lv_hex
                         sub = zabaputil_cl_util_pdf_writer=>hex( |\nxref\n| ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_pos > 0 ) ).

    " from the table to the end the file is ASCII
    lv_x = substring( val = lv_hex
                      off = lv_pos + 2 ).
    lv_tail = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( lv_x ).
    SPLIT lv_tail AT |\n| INTO TABLE DATA(lt_line).

    cl_abap_unit_assert=>assert_equals( exp = `xref`
                                        act = lt_line[ 1 ] ).
    DATA(lv_range) = lt_line[ 2 ].
    SPLIT lv_range AT ` ` INTO DATA(lv_first) DATA(lv_size).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = lv_first ).
    lv_count = lv_size.
    cl_abap_unit_assert=>assert_equals( exp = `0000000000 65535 f `
                                        act = lt_line[ 3 ] ).

    lv_id = 1.
    WHILE lv_id < lv_count.
      DATA(lv_entry) = lt_line[ lv_id + 3 ].
      cl_abap_unit_assert=>assert_equals( exp = 19
                                          act = strlen( lv_entry ) ).
      lv_offset = substring( val = lv_entry
                             len = 10 ).
      lv_expect = zabaputil_cl_util_pdf_writer=>hex( |{ lv_id } 0 obj\n| ).
      cl_abap_unit_assert=>assert_equals( exp = lv_expect
                                          act = substring( val = lv_hex
                                                           off = lv_offset * 2
                                                           len = strlen( lv_expect ) ) ).
      lv_id = lv_id + 1.
    ENDWHILE.

    cl_abap_unit_assert=>assert_equals( exp = `trailer`
                                        act = lt_line[ lv_count + 3 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `startxref`
                                        act = lt_line[ lv_count + 5 ] ).
    lv_offset = lt_line[ lv_count + 6 ].
    cl_abap_unit_assert=>assert_equals( exp = lv_pos DIV 2 + 1
                                        act = lv_offset ).
    cl_abap_unit_assert=>assert_equals( exp = `%%EOF`
                                        act = lt_line[ lv_count + 7 ] ).

  ENDMETHOD.

  METHOD num.
    result = zabaputil_cl_util_pdf_writer=>num( val ).
  ENDMETHOD.

  METHOD unit_invalid.
    TRY.
        zabaputil_cl_util_pdf=>create( unit = `px` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD format_invalid.
    TRY.
        zabaputil_cl_util_pdf=>create( format = `B5` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_pdf=>create( )->add_page( format = `B5` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD scale_of_units.
    cl_abap_unit_assert=>assert_equals( exp = `1` act = num( zabaputil_cl_util_pdf=>create( )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2.835` act = num( zabaputil_cl_util_pdf=>create( unit = `mm` )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `28.346` act = num( zabaputil_cl_util_pdf=>create( unit = `CM` )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `72` act = num( zabaputil_cl_util_pdf=>create( unit = `in` )->scale( ) ) ).
  ENDMETHOD.

  METHOD page_default.
    DATA(lo_page) = zabaputil_cl_util_pdf=>create( )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->height_pt( ) ) ).

    lo_page = zabaputil_cl_util_pdf=>create( format      = `letter`
                                        orientation = `l` )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `792` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `612` act = num( lo_page->height_pt( ) ) ).
  ENDMETHOD.

  METHOD page_formats.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    DATA(lo_page) = lo_pdf->add_page( format = `A5` ).
    cl_abap_unit_assert=>assert_equals( exp = `419.53` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( format      = `A3`
                                orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `1190.55` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( format = `Legal` ).
    cl_abap_unit_assert=>assert_equals( exp = `1008` act = num( lo_page->height_pt( ) ) ).
  ENDMETHOD.

  METHOD page_turned.
    " the orientation alone turns the format of the document
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    DATA(lo_page) = lo_pdf->add_page( orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( orientation = `P` ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).

    lo_pdf = zabaputil_cl_util_pdf=>create( orientation = `L` ).
    lo_page = lo_pdf->add_page( orientation = `P` ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).
    lo_page = lo_pdf->add_page( orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->width_pt( ) ) ).
  ENDMETHOD.

  METHOD page_custom_size.
    " 100 mm x 50 mm in points
    DATA(lo_page) = zabaputil_cl_util_pdf=>create( unit = `mm` )->add_page( width  = 100
                                                                     height = 50 ).
    cl_abap_unit_assert=>assert_equals( exp = `283.465` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `141.732` act = num( lo_page->height_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `100` act = num( lo_page->width( ) ) ).
  ENDMETHOD.

  METHOD page_by_number.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_pdf->page_count( ) ).
    DATA(lo_first) = lo_pdf->add_page( ).
    DATA(lo_second) = lo_pdf->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_pdf->page( 1 ) = lo_first ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_pdf->page( 2 ) = lo_second ) ).
    TRY.
        lo_pdf->page( 0 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        lo_pdf->page( 3 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD font_once_per_name.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    DATA(lo_font) = lo_pdf->font( ).
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_font->resource( ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_pdf->font( `Helvetica` ) = lo_font ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F2` act = lo_pdf->font( `Courier` )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_pdf->font( `Helvetica` )->resource( ) ).
  ENDMETHOD.

  METHOD font_unknown.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    TRY.
        lo_pdf->font( `Arial` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    " a font that could not be created takes no number
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_pdf->font( `Courier` )->resource( ) ).
  ENDMETHOD.

  METHOD resources_numbered.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->font( ).
    cl_abap_unit_assert=>assert_equals( exp = `F2` act = lo_pdf->font_ttf( font_format_4( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F3` act = lo_pdf->font_ttf( font_format_4( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I1` act = lo_pdf->image( image_rgb( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I2` act = lo_pdf->image( image_rgb( ) )->resource( ) ).
  ENDMETHOD.

  METHOD render_structure.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( orientation = `L` ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).

    " resources 1, page tree 2, a content stream and a page per page,
    " catalog 7, information 8
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Font << >> /XObject << >> >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.28 841.89] /Resources 1 0 R /Contents 3 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 841.89 595.28] /Resources 1 0 R /Contents 5 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Pages /Kids [ 4 0 R 6 0 R ] /Count 2 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Catalog /Pages 2 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Size 9 /Root 7 0 R /Info 8 0 R >>` ) ).
  ENDMETHOD.

  METHOD render_content.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( `Courier` ) ).
    lo_page->text( x   = 10
                   y   = 41
                   val = `Hi` ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Font << /F1 1 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = |<< /Length 38 >>\nstream\nBT /F1 12 Tf 10 800.89 Td <4869> Tj ET\nendstream| ) ).
  ENDMETHOD.

  METHOD render_info.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title  = `Ti`
                      author = `A` ).
    " set again: the later value counts, an empty one changes nothing
    lo_pdf->set_info( author = `B` ).
    DATA(lv_file) = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Title <FEFF00540069> /Author <FEFF0042> /Producer (abap-util) >>` ) ).

    lv_file = zabaputil_cl_util_pdf=>create( compress = abap_false )->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Producer (abap-util) >>` ) ).
  ENDMETHOD.

  METHOD render_without_page.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Count 1 >>` ) ).
  ENDMETHOD.

  METHOD render_twice.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) ).
    lo_page->text( x   = 10
                   y   = 20
                   val = `AB` ).
    DATA(lv_first) = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = lo_pdf->render( ) ).
  ENDMETHOD.

  METHOD render_link.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->link( x   = 0
                   y   = 0
                   w   = 10
                   h   = 10
                   url = `https://a.b` ).
    lo_page->link( x   = 0
                   y   = 20
                   w   = 10
                   h   = 10
                   url = `https://c.d` ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Contents 3 0 R /Annots [ 4 0 R 5 0 R ] >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |4 0 obj\n<< /Type /Annot /Subtype /Link | ) ).
  ENDMETHOD.

  METHOD render_all_resources.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( ) )->text( x   = 10
                                                y   = 20
                                                val = `a` ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) )->text( x   = 10
                                                                    y   = 40
                                                                    val = `AB` ).
    lo_page->image( image = lo_pdf->image( image_rgb( ) )
                    x     = 10
                    y     = 60 ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    " Helvetica is object 1, the embedded font ends with object 6, the image is 7
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `/Font << /F1 1 0 R /F2 6 0 R >> /XObject << /I1 7 0 R >> >>` ) ).
  ENDMETHOD.

  METHOD render_deflated.
    " the default: streams are deflated where CL_ABAP_GZIP is there
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( ) ).
    DO 50 TIMES.
      lo_page->text( x   = 10
                     y   = sy-index * 12
                     val = `The same line again and again` ).
    ENDDO.
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    TRY.
        zabaputil_cl_util_pdf_context=>gzip_compress( CONV xstring( `00` ) ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Filter /FlateDecode` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( xstrlen( lv_file ) < xstrlen(
        zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( lo_page->content( ) ) ) ) ).
  ENDMETHOD.

  METHOD bookmarks_outline.
    " in hex: the file starts with bytes that are no UTF-8
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( ).
    lo_pdf->add_bookmark( `One` ).
    lo_pdf->add_bookmark( title = `Deeper`
                          level = 3
                          y     = 100 ).
    lo_pdf->add_bookmark( title = `Two`
                          page  = 1 ).
    lv_hex = lo_pdf->render( ).
    " 1 the resources, 2 the page tree, 3 and 4 the pages reserved before
    " their contents 5 and 6; then the outline 7 and its entries 8 to 10
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<< /Type /Outlines /First 8 0 R /Last 10 0 R /Count 3 >>` ) ) ).
    " One: the last page so far, Deeper one level below (not two), Two after it
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        |/Parent 7 0 R /Next 10 0 R /First 9 0 R /Last 9 0 R /Count 1 /Dest [4 0 R /XYZ 0 841.89 null]| ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        |/Parent 8 0 R /Dest [4 0 R /XYZ 0 741.89 null]| ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        |/Parent 7 0 R /Prev 8 0 R /Dest [3 0 R /XYZ 0 841.89 null]| ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `/Outlines 7 0 R /PageMode /UseOutlines >>` ) ) ).
  ENDMETHOD.

  METHOD link_to_page.
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->link_page( x        = 10
                                    y        = 10
                                    w        = 100
                                    h        = 20
                                    page     = 2
                                    target_y = 41 ).
    lo_pdf->add_page( ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<< /Type /Annot /Subtype /Link /Rect [10 811.89 110 831.89] /Border [0 0 0] /Dest [4 0 R /XYZ 0 800.89 null] >>` ) ) ).
    " a page the document does not have: no link
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->link_page( x    = 10
                                    y    = 10
                                    w    = 100
                                    h    = 20
                                    page = 5 ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Dest` ) ) ).
  ENDMETHOD.

  METHOD attachments.
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach( name         = `b.xml`
                    content      = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                    mime         = `text/xml`
                    relationship = `Alternative` ).
    lo_pdf->attach( name    = `a.txt`
                    content = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `hello` ) ).
    lv_hex = lo_pdf->render( ).
    " the file as it is, its media type a PDF name
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        |<< /Type /EmbeddedFile /Subtype /text#2Fxml /Params << /Size 4 /ModDate (D:| ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |stream\n<x/>\nendstream| ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        |/UF <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `b.xml` ) }> /AFRelationship /Alternative /EF << /F | ) ) ).
    " in the catalog: the names in their order, a.txt first
    DATA(lv_a) = zabaputil_cl_util_pdf_writer=>hex_utf16( `a.txt` ).
    DATA(lv_b) = zabaputil_cl_util_pdf_writer=>hex_utf16( `b.xml` ).
    DATA(lv_names) = zabaputil_cl_util_pdf_writer=>hex(
        |/Names << /EmbeddedFiles << /Names [ <{ lv_a }> 6 0 R <{ lv_b }> 8 0 R ] >> >> /AF [ 6 0 R 8 0 R ] >>| ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS lv_names ) ).
    " one name once: attached again, it is replaced
    lo_pdf->attach( name    = `a.txt`
                    content = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `again` ) ).
    lv_hex = lo_pdf->render( ).
    DATA(lv_octets) = zabaputil_cl_util_pdf_writer=>hex( `/Type /EmbeddedFile /Subtype /application#2Foctet-stream` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = lv_octets ) ).
  ENDMETHOD.

  METHOD invoice.
    " PDF/A-3 with the XML and the metadata of Factur-X; a page without
    " text needs no font
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<rsm:CrossIndustryInvoice/>` ) ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfaid:part>3</pdfaid:part>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<fx:DocumentFileName>factur-x.xml</fx:DocumentFileName><fx:Version>1.0</fx:Version>` &&
        `<fx:ConformanceLevel>EN 16931</fx:ConformanceLevel>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<pdfaSchema:prefix>fx</pdfaSchema:prefix>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/AFRelationship /Alternative` ) ) ).

    " XRechnung: its own file name; MINIMUM: data beside the document
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( xml   = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                            level = `xrechnung` ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<fx:DocumentFileName>xrechnung.xml</fx:DocumentFileName>` ) ) ).
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( xml   = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                            level = `MINIMUM` ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/AFRelationship /Data` ) ) ).

    TRY.
        lo_pdf->attach_invoice( xml   = zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                                level = `COMFORT` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD form_fields.
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->field_text( name  = `name`
                                     x     = 100
                                     y     = 100
                                     w     = 200
                                     h     = 20
                                     value = `Ada` )->field_checkbox( name    = `ok`
                                                                      x       = 100
                                                                      y       = 130
                                                                      w       = 10
                                                                      checked = abap_true ).
    lv_hex = lo_pdf->render( ).
    " the form in the catalog, with its fonts
    DATA(lv_form) = zabaputil_cl_util_pdf_writer=>hex( `/AcroForm << /Fields [ 7 0 R 10 0 R ] /DA (/Helv 0 Tf 0 g) ` &&
                                                  `/DR << /Font << /Helv 4 0 R /ZaDb 5 0 R >> >> >>` ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS lv_form ) ).
    " a text field: its name and value in UTF-16, its appearance with the value
    DATA(lv_name) = zabaputil_cl_util_pdf_writer=>hex_utf16( `name` ).
    DATA(lv_value) = zabaputil_cl_util_pdf_writer=>hex_utf16( `Ada` ).
    DATA(lv_widget) = zabaputil_cl_util_pdf_writer=>hex(
        |<< /Type /Annot /Subtype /Widget /F 4 /Rect [100 721.89 300 741.89] /T <{ lv_name }> | &&
        |/FT /Tx /V <{ lv_value }> /DA (/Helv 10 Tf 0 g)| ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS lv_widget ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `Tf 0 g 2 7 Td <416461> Tj ET Q EMC` ) ) ).
    " a check box: on, two appearances
    DATA(lv_box) = zabaputil_cl_util_pdf_writer=>hex( `/FT /Btn /V /Yes /AS /Yes /DA (/ZaDb 0 Tf 0 g) /MK << /CA (4) /BC [0.5] >> ` &&
                                                 `/AP << /N << /Yes 8 0 R /Off 9 0 R >> >> >>` ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS lv_box ) ).
    " the widgets are the annotations of the page
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Annots [ 7 0 R 10 0 R ]` ) ) ).
  ENDMETHOD.

  METHOD language_in_catalog.
    " a language alone tags nothing
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_language( ` de-DE ` ).
    DATA(lv_file) = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/Lang <{ zabaputil_cl_util_pdf_writer=>hex( `de-DE` ) }> >>| ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `/StructTreeRoot` ) ).
    cl_abap_unit_assert=>assert_false( lo_pdf->structure( )->is_active( ) ).
  ENDMETHOD.

  METHOD pdfua_tagged_file.
    " a heading, a frame nobody reads, a paragraph on the second page
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    DATA(lo_font) = lo_pdf->font_ttf( font_format_4( ) ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_font ).
    lo_page->tag_begin( tag = `H1` )->text( x   = 10
                                            y   = 20
                                            val = `A` )->tag_end( ).
    lo_page->rect( x = 5
                   y = 5
                   w = 100
                   h = 30 ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_font ).
    lo_page->tag_begin( tag = `P` )->text( x   = 10
                                           y   = 20
                                           val = `B` )->tag_end( ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).

    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `%PDF-1.7` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/Lang <{ zabaputil_cl_util_pdf_writer=>hex( `en` ) }> /MarkInfo << /Marked true >> /StructTreeRoot | ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/ViewerPreferences << /DisplayDocTitle true >> /Metadata ` ) ).
    " the pages: their place in the parent tree, their marks
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` /StructParents 1 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/H1 << /MCID 0 >> BDC\nBT | ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |EMC\n/Artifact BMC\n5 806.89 100 30 re S\nEMC| ) ).
    " the tree: both below the Document
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Type /StructElem /S /H1 /P ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Type /StructElem /S /P /P ` ) ).
    " what it claims to be, and no more: no output intent, no PDF/A
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<pdfuaid:part>1</pdfuaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<dc:title><rdf:Alt><rdf:li xml:lang="x-default">AB</rdf:li>` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `pdfaid` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `pdfaExtension` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `/OutputIntents` ) ).
  ENDMETHOD.

  METHOD pdfua_links.
    " a link is in the structure: the annotation names its key, the key
    " leads to the Link, the Link refers to the annotation - and the
    " tabulator follows the structure
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->link( x   = 0
                   y   = 0
                   w   = 10
                   h   = 10
                   url = `https://example.org` ).
    lo_page->link_page( x    = 0
                        y    = 20
                        w    = 10
                        h    = 10
                        page = 2 ).
    lo_pdf->add_page( ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    " two pages: the keys of the annotations are 2 and 3
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Subtype /Link /StructParent 2 /Rect [` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Border [0 0 0] /StructParent 3 /Contents <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Page 2` ) }> /Dest| ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` ] /Tabs /S /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/S /Link /P ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/K [ << /Type /OBJR /Obj ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/ParentTreeNextKey 4 >>` ) ).
  ENDMETHOD.

  METHOD pdfua_needs.
    " a title, a language, embedded fonts - and to be asked for first
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_language( `en` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no title` ).
      CATCH zabaputil_cx_util_pdf_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `title` ) ).
    ENDTRY.

    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_info( title = `AB` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no language` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `language` ) ).
    ENDTRY.

    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_info( title = `AB` )->set_language( `en` ).
    lo_pdf->font( `Helvetica` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `a standard font` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `PDF/UA: the standard font Helvetica` ) ).
    ENDTRY.

    " what is drawn already is neither content nor artifact
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->add_page( )->line( x1 = 0
                               y1 = 0
                               x2 = 10
                               y2 = 10 ).
    TRY.
        lo_pdf->set_pdfua( ).
        cl_abap_unit_assert=>fail( `after drawing` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    " an empty page is none; asked twice it is the same document
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->add_page( ).
    lo_pdf->set_pdfua( )->set_pdfua( ).
    lo_pdf->page( 1 )->line( x1 = 0
                             y1 = 0
                             x2 = 10
                             y2 = 10 ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_pdf->page( 1 )->content( ) CS `/Artifact BMC` ) ).
  ENDMETHOD.

  METHOD pdfua_with_pdfa.
    " both, and an invoice: PDF/A wants the properties of the other two
    " described - in one description, a schema each
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `<rsm:CrossIndustryInvoice/>` ) ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex(
        `<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance></rdf:Description>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfuaid:part>1</pdfuaid:part>` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `<pdfaExtension:schemas>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfaSchema:prefix>fx</pdfaSchema:prefix>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfaSchema:prefix>pdfuaid</pdfaSchema:prefix>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/OutputIntents [` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/StructTreeRoot ` ) ) ).
    " rendered again, the schema of PDF/UA is there once
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `<pdfaSchema:prefix>pdfuaid</pdfaSchema:prefix>` ) ) ).
  ENDMETHOD.

  METHOD signature_in_its_room.
    " the file has room for the signature; the signer gets every byte
    " around that room, and the byte range says which they are
    DATA lv_hex    TYPE string.
    DATA lv_signed TYPE string.
    DATA(lo_signer) = NEW lcl_signer( ).
    lo_signer->mv_signature = `3082ABCDEF`.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 16 ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    lv_hex = lv_file.
    lv_signed = lo_signer->mv_data.

    " the signature in hex digits, zeros up to the 16 bytes
    DATA(lv_contents) = zabaputil_cl_util_pdf_writer=>hex( `/Contents <3082ABCDEF0000000000000000000000> /M (D:` ).
    DATA(lv_at) = find( val = lv_hex
                        sub = lv_contents ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_at > 0 ) ).
    " the bracket that opens the signature and the byte behind the one that closes it
    DATA(lv_open) = lv_at DIV 2 + 10.
    DATA(lv_close) = lv_open + 34.
    DATA(lv_total) = strlen( lv_hex ) DIV 2.
    " the byte range: as wide as its room, blanks behind the numbers
    DATA(lv_range) = |/ByteRange [0 { lv_open } { lv_close } { lv_total - lv_close }|.
    lv_range = zabaputil_cl_util_pdf_context=>c_pad_right( val = lv_range
                                                       len = 46 ) && `] /Contents `.
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = lv_range && `<` ) ).
    " what was signed: the file without the signature and its brackets
    cl_abap_unit_assert=>assert_equals( exp = lv_total - 34
                                        act = strlen( lv_signed ) DIV 2 ).
    cl_abap_unit_assert=>assert_equals( exp = substring( val = lv_hex
                                                         len = lv_open * 2 ) && substring( val = lv_hex
                                                                                           off = lv_close * 2 )
                                        act = lv_signed ).
    " the bytes that were signed carry their own range
    cl_abap_unit_assert=>assert_true( xsdbool( lv_signed CS zabaputil_cl_util_pdf_writer=>hex( lv_range ) ) ).
  ENDMETHOD.

  METHOD signature_field.
    " an invisible field on the first page, announced in the catalog, in
    " a file of PDF 1.6; what the signature says about itself
    DATA(lo_signer) = NEW lcl_signer( ).
    lo_signer->mv_signature = `30`.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer    = lo_signer
                           name      = `Ada`
                           reason    = `Approved`
                           location  = `Bonn`
                           contact   = `ada@example.org`
                           size      = 4
                           subfilter = `ETSI.CAdES.detached` ).
    DATA(lv_file) = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `%PDF-1.6` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = `<< /Type /Annot /Subtype /Widget /FT /Sig /T (Signature1) /TU (Signature) /V 4 0 R /F 132 /Rect [0 0 0 0] >>` ) ).
    " once, on the first page
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Annots [ 5 0 R ] >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/AcroForm << /Fields [ 5 0 R ] /SigFlags 3 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Sig /Filter /Adobe.PPKLite /SubFilter /ETSI.CAdES.detached /ByteRange [0 ` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Name <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Ada` ) }> | &&
               |/Reason <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Approved` ) }> | &&
               |/Location <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Bonn` ) }> | &&
               |/ContactInfo <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `ada@example.org` ) }> >>| ) ).
    " next to the fields of a form: one AcroForm for both
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->field_text( name = `a`
                                     x    = 10
                                     y    = 10
                                     w    = 100
                                     h    = 20 ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    lv_file = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `>> >> /SigFlags 3 >>` ) ).
    " without a signer, no file changes
    lo_pdf = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    cl_abap_unit_assert=>assert_false( has( file = lo_pdf->render( )
                                            text = `/AcroForm` ) ).
  ENDMETHOD.

  METHOD signature_refused.
    DATA(lo_signer) = NEW lcl_signer( ).
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
    lo_pdf->add_page( ).
    " a signer that returns nothing
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no signature` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    " more than there is room for
    lo_signer->mv_signature = `3082010203`.
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `too long` ).
      CATCH zabaputil_cx_util_pdf_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `5 bytes, the room is for 4` ) ).
    ENDTRY.
    " exactly as much is fine
    lo_signer->mv_signature = `30820102`.
    cl_abap_unit_assert=>assert_true( has( file = lo_pdf->render( )
                                           text = `/Contents <30820102> /M` ) ).
    " no room at all
    TRY.
        lo_pdf->set_signature( signer = lo_signer
                               size   = 0 ).
        cl_abap_unit_assert=>fail( `no room` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    " signed or encrypted
    lo_pdf->set_password( `secret` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `encrypted` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `signed or encrypted` ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD signature_tagged.
    " in a tagged file the field is a Form element of the structure
    DATA(lo_signer) = NEW lcl_signer( ).
    lo_signer->mv_signature = `30`.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    DATA(lv_file) = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/F 132 /Rect [0 0 0 0] /StructParent 1 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` ] /Tabs /S /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/S /Form /P | ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Alt <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Signature` ) }>| ) ).
    " written once more: still one Form with one annotation
    DATA lv_hex TYPE string.
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `/S /Form ` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `/Type /OBJR` ) ) ).
  ENDMETHOD.

  METHOD pdfua_rendered_twice.
    " a tagged file with a link, written twice: the link is in the
    " structure once, with the number its annotation has this time
    DATA lv_hex TYPE string.
    DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( )->link( x   = 0
                               y   = 0
                               w   = 10
                               h   = 10
                               url = `https://example.org` ).
    lo_pdf->render( ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `/Type /OBJR` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabaputil_cl_util_pdf_writer=>hex( `/S /Link ` ) ) ).
  ENDMETHOD.

ENDCLASS.
