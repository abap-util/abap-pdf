CLASS ltcl_layout DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_row,
        name TYPE string,
        qty  TYPE i,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA mo_pdf    TYPE REF TO zabaputil_cl_util_pdf.
    DATA mo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    DATA mo_font   TYPE REF TO zabaputil_if_util_pdf_font.

    METHODS markup_escaped_bracket  FOR TESTING.
    METHODS table_right_to_left     FOR TESTING.
    METHODS indent_moves_the_margin FOR TESTING.
    METHODS right_to_left_lines     FOR TESTING.
    METHODS right_to_left_markup    FOR TESTING.
    METHODS right_to_left_justified FOR TESTING.
    METHODS tagged_paragraphs       FOR TESTING.
    METHODS tagged_over_pages       FOR TESTING.
    METHODS tagged_table            FOR TESTING.
    METHODS tagged_table_repeats    FOR TESTING.
    METHODS tagged_margins          FOR TESTING.

    METHODS setup.

    "! A new document and layout, as every test begins with
    METHODS fresh.

    METHODS wrap_at_width           FOR TESTING.
    METHODS wrap_exact_fit          FOR TESTING.
    METHODS wrap_long_word          FOR TESTING.
    METHODS wrap_blanks             FOR TESTING.
    METHODS default_margins         FOR TESTING.
    METHODS text_first_line         FOR TESTING.
    METHODS text_aligned            FOR TESTING.
    METHODS text_wraps              FOR TESTING.
    METHODS text_line_feeds         FOR TESTING.
    METHODS text_page_break         FOR TESTING.
    METHODS text_without_font       FOR TESTING.
    METHODS text_color              FOR TESTING.
    METHODS line_height_factor      FOR TESTING.
    METHODS space_and_cursor        FOR TESTING.
    METHODS page_break_explicit     FOR TESTING.
    METHODS rule_line               FOR TESTING.
    METHODS table_cells             FOR TESTING.
    METHODS table_cell_wraps        FOR TESTING.
    METHODS table_page_break        FOR TESTING.
    METHODS table_by_position       FOR TESTING.
    METHODS table_header_font       FOR TESTING.
    METHODS table_without_columns   FOR TESTING.
    METHODS table_from_texts        FOR TESTING.
    METHODS table_nested_component  FOR TESTING.
    METHODS table_total             FOR TESTING.
    METHODS table_subtotal          FOR TESTING.
    METHODS table_carry_over        FOR TESTING.
    METHODS table_row_higher_page   FOR TESTING.
    METHODS table_zebra             FOR TESTING.
    METHODS table_border_none       FOR TESTING.
    METHODS table_border_rows       FOR TESTING.
    METHODS table_barcode_column    FOR TESTING.
    METHODS table_matrix_column     FOR TESTING.
    METHODS table_barcode_invalid   FOR TESTING.
    METHODS area_lines_and_parts    FOR TESTING.
    METHODS area_first_page         FOR TESTING.
    METHODS area_image              FOR TESTING.
    METHODS markup_wraps            FOR TESTING.
    METHODS markup_plain_brackets   FOR TESTING.
    METHODS markup_fonts_and_lines  FOR TESTING.
    METHODS markup_font_styles      FOR TESTING.
    METHODS justified               FOR TESTING.
    METHODS justified_markup        FOR TESTING.
    METHODS paragraph_spacing       FOR TESTING.
    METHODS keep_lines_orphan       FOR TESTING.
    METHODS keep_lines_widow        FOR TESTING.
    METHODS keep_lines_together     FOR TESTING.

    "! Words of four characters, aa01 aa02 ...: 16 make a line
    METHODS words
      IMPORTING
        val           TYPE i
        from          TYPE i DEFAULT 1
      RETURNING
        VALUE(result) TYPE string.
    METHODS finish_page_numbers     FOR TESTING.
    METHODS finish_header           FOR TESTING.
    METHODS finish_once             FOR TESTING.
    METHODS finish_nothing_to_do    FOR TESTING.

    METHODS num
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

    "! How often a text is shown on a page
    METHODS shown
      IMPORTING
        page          TYPE i
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.

CLASS ltcl_layout IMPLEMENTATION.

  METHOD setup.
    fresh( ).
  ENDMETHOD.

  METHOD fresh.
    " A4 in points with a margin of 50: the lines are 495.28 wide and end
    " at 791.89. Courier at 10 points: 6 points per character, a line
    " every 12.5 points, 59 lines per page
    mo_pdf = zabaputil_cl_util_pdf=>create( ).
    mo_font = mo_pdf->font( `Courier` ).
    CREATE OBJECT mo_layout EXPORTING PDF = mo_pdf.
    mo_layout->set_margins( left   = 50
                            top    = 50
                            right  = 50
                            bottom = 50 ).
    mo_layout->set_font( mo_font ).
  ENDMETHOD.

  METHOD num.
    result = zabaputil_cl_util_pdf_writer=>num( val ).
  ENDMETHOD.

  METHOD shown.
    result = count( val = mo_pdf->page( page )->content( )
                    sub = |{ mo_font->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD wrap_at_width.
    " 60 points are ten characters
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_line.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_line.
    DATA temp4 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `aaaa bbbb cccc`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
    temp2 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `aaaa bbbb` act = <temp1> ).
    temp4 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `cccc` act = <temp3> ).
  ENDMETHOD.

  METHOD wrap_exact_fit.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_line.
    DATA temp6 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `aaaa bbbbb`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_line ) ).
    temp6 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `aaaa bbbbb` act = <temp5> ).

    lt_line = mo_layout->wrap( val   = `aaaa bbbbbb`
                               width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
  ENDMETHOD.

  METHOD wrap_long_word.
    " a word wider than the line is cut; what follows goes on behind its rest
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_line.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_line.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_line.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_line.
    DATA temp14 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `ab xxxxxxxxxxxxxxxxxxxxxxxxx yy`
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lines( lt_line ) ).
    temp8 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ab` act = <temp7> ).
    temp10 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxxxxxxx` act = <temp9> ).
    temp12 = sy-tabix.
    READ TABLE lt_line INDEX 3 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxxxxxxx` act = <temp11> ).
    temp14 = sy-tabix.
    READ TABLE lt_line INDEX 4 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xxxxx yy` act = <temp13> ).
  ENDMETHOD.

  METHOD wrap_blanks.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_line.
    DATA temp16 LIKE sy-tabix.
    lt_line = mo_layout->wrap( val   = `  a   b  `
                                     width = 60 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_line ) ).
    temp16 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a b` act = <temp15> ).
    cl_abap_unit_assert=>assert_initial( mo_layout->wrap( val   = ``
                                                          width = 60 ) ).
    cl_abap_unit_assert=>assert_initial( mo_layout->wrap( val   = `   `
                                                          width = 60 ) ).
  ENDMETHOD.

  METHOD default_margins.
    " 20 mm on every side, in the unit of the document
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    lo_pdf = zabaputil_cl_util_pdf=>create( unit = `mm` ).
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page( ).
    cl_abap_unit_assert=>assert_equals( exp = `20` act = num( lo_layout->y( ) ) ).

    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page( ).
    cl_abap_unit_assert=>assert_equals( exp = `56.693` act = num( lo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD text_first_line.
    " nothing is there until content arrives
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    " the line is 12.5 high, the letters (6.29 above and 1.57 below the
    " baseline) are centred in it: the baseline is 8.61 below the top
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 783.28 Td <4869> Tj ET`
                                        act = mo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD text_aligned.
    " twelve points wide: it ends at 545.28, or is centred around 297.64
    mo_layout->text( val   = `Hi`
                     align = `R` ).
    mo_layout->text( val   = `Hi`
                     align = `c` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 533.28 783.28 Td <4869> Tj ET\nBT /F1 10 Tf 291.64 770.78 Td <4869> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD text_wraps.
    " 82 characters fit into 495.28 points, the 83rd starts a new line
    DATA lv_text TYPE string.
    DO 20 TIMES.
      lv_text = lv_text && `abcd `.
    ENDDO.
    mo_layout->text( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `75` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `abcd abcd abcd abcd` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 1
        act = shown( page = 1
                     text = `abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd abcd` ) ).
  ENDMETHOD.

  METHOD text_line_feeds.
    " four lines, the third one empty; a Windows line end is one line end
    mo_layout->text( |a\nb\n\nc| ).
    cl_abap_unit_assert=>assert_equals( exp = `100` act = num( mo_layout->y( ) ) ).
    mo_layout->text( |d\r\ne| ).
    cl_abap_unit_assert=>assert_equals( exp = `125` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `e` ) ).
  ENDMETHOD.

  METHOD text_page_break.
    DO 59 TIMES.
      mo_layout->text( `x` ).
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    mo_layout->text( `y` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 59
                                        act = shown( page = 1
                                                     text = `x` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 783.28 Td <79> Tj ET`
                                        act = mo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD text_without_font.
    DATA lo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = mo_pdf.
    TRY.
        lo_layout->text( `Hi` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        lo_layout->wrap( val   = `Hi`
                         width = 10 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD text_color.
    mo_layout->set_color( `0000FF` ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = `q 0 0 1 rg BT /F1 10 Tf 50 783.28 Td <4869> Tj ET Q`
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD line_height_factor.
    mo_layout->set_line_height( 2 ).
    mo_layout->text( |a\nb| ).
    cl_abap_unit_assert=>assert_equals( exp = `90` act = num( mo_layout->y( ) ) ).

    " and the font size counts
    mo_layout->set_font( font = mo_font
                         size = 20 ).
    mo_layout->text( `c` ).
    cl_abap_unit_assert=>assert_equals( exp = `130` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD space_and_cursor.
    mo_layout->add_space( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `70` act = num( mo_layout->y( ) ) ).
    " without a height it is one line
    mo_layout->add_space( ).
    cl_abap_unit_assert=>assert_equals( exp = `82.5` act = num( mo_layout->y( ) ) ).
    mo_layout->set_y( 300 ).
    cl_abap_unit_assert=>assert_equals( exp = `300` act = num( mo_layout->y( ) ) ).
    mo_layout->text( `Hi` ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 50 533.28 Td <4869> Tj ET`
                                        act = mo_layout->page( )->content( ) ).
  ENDMETHOD.

  METHOD page_break_explicit.
    DATA temp1 TYPE xsdboolean.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `b` ) ).
    temp1 = boolc( mo_layout->page( ) = mo_pdf->page( 2 ) ).
    cl_abap_unit_assert=>assert_true( temp1 ).

    " as the first thing it leaves an empty first page
    lo_pdf = zabaputil_cl_util_pdf=>create( ).
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->page_break( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD rule_line.
    " half a line of space, the line from margin to margin, half a line
    mo_layout->rule( ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = |0.6 0.6 0.6 RG\n0.5 w\n50 785.64 m 545.28 785.64 l S|
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD table_cells.
    DATA temp17 TYPE ty_t_row.
    DATA temp18 LIKE LINE OF temp17.
    DATA lt_row LIKE temp17.
    DATA temp19 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp20 LIKE LINE OF temp19.
    DATA lv_content TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    CLEAR temp17.
    temp18-name = `Nut`.
    temp18-qty = 7.
    INSERT temp18 INTO TABLE temp17.
    temp18-name = `Bolt`.
    temp18-qty = 12.
    INSERT temp18 INTO TABLE temp17.
    lt_row = temp17.
    CLEAR temp19.
    temp20-name = `NAME`.
    temp20-title = `Name`.
    temp20-width = 100.
    temp20-align = `L`.
    INSERT temp20 INTO TABLE temp19.
    temp20-name = `QTY`.
    temp20-title = `Qty`.
    temp20-width = 0.
    temp20-align = `R`.
    INSERT temp20 INTO TABLE temp19.
    mo_layout->table( columns = temp19
                      rows    = lt_row ).

    " a row is one line and three points above and below it: 18.5. The
    " second column takes the rest of the 495.28 points
    cl_abap_unit_assert=>assert_equals( exp = `105.5` act = num( mo_layout->y( ) ) ).
    lv_content = mo_pdf->page( 1 )->content( ).

    " the header row is filled, the rows below are outlined
    temp2 = boolc( lv_content CS |0.91 0.91 0.91 rg\n50 773.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( lv_content CS `150 773.39 395.28 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( lv_content CS `50 754.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp5 = boolc( lv_content CS `150 736.39 395.28 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp5 ).

    " left: three points from the line. Right: it ends three points before
    " the line at 545.28 - `7` is 6 wide, `12` is 12 wide
    temp6 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 780.28 Td <4E616D65> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp6 ).
    temp7 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 761.78 Td <4E7574> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp7 ).
    temp8 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 536.28 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp8 ).
    temp9 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 530.28 743.28 Td <3132> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp9 ).
  ENDMETHOD.

  METHOD table_barcode_column.
    " the name as text and as Code 128: the header row stays a text, a data
    " row is as many lines high as the bars need - 30 points are three
    " lines of 12.5 - and an empty cell is an empty cell of one line
    DATA temp21 TYPE ty_t_row.
    DATA temp22 LIKE LINE OF temp21.
    DATA lt_row LIKE temp21.
    DATA temp23 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp24 LIKE LINE OF temp23.
    DATA lv_content TYPE string.
    DATA temp10 TYPE xsdboolean.
    DATA lv_modules TYPE string.
    DATA temp11 TYPE xsdboolean.
    CLEAR temp21.
    temp22-name = `AB`.
    temp22-qty = 1.
    INSERT temp22 INTO TABLE temp21.
    temp22-name = ``.
    temp22-qty = 2.
    INSERT temp22 INTO TABLE temp21.
    lt_row = temp21.
    CLEAR temp23.
    CLEAR temp24.
    temp24-name = `NAME`.
    temp24-title = `Name`.
    temp24-width = 100.
    temp24-align = `L`.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp24.
    temp24-name = `NAME`.
    temp24-title = `Code`.
    temp24-width = 200.
    temp24-symbology = `CODE128`.
    temp24-height = 30.
    INSERT temp24 INTO TABLE temp23.
    mo_layout->table( columns = temp23
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `130.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `AB` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Code` ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp10 = boolc( lv_content CS `50 729.89 100 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp10 ).

    " one filled rectangle per bar, 3 points below the top of the row and
    " 30 high; the first behind the padding and the quiet zone of ten
    " modules - 194 points are the 57 modules of the symbol and 20 more
    lv_modules = zabaputil_cl_util_pdf_barcode=>code128( `AB` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 + count( val = lv_modules
                                                         sub = `01` )
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    temp11 = boolc( lv_content CS `178.195 740.39 5.039 30 re f` ).
    cl_abap_unit_assert=>assert_true( temp11 ).
  ENDMETHOD.

  METHOD table_matrix_column.
    " a QR code is square: the width of the column inside its padding, or
    " the height when that is smaller
    DATA temp25 TYPE ty_t_row.
    DATA temp26 LIKE LINE OF temp25.
    DATA lt_row LIKE temp25.
    DATA temp27 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp29 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp30 LIKE LINE OF temp29.
    CLEAR temp25.
    temp26-name = `AB`.
    temp26-qty = 1.
    INSERT temp26 INTO TABLE temp25.
    lt_row = temp25.
    CLEAR temp27.
    temp28-name = `NAME`.
    temp28-width = 56.
    temp28-symbology = `QR`.
    INSERT temp28 INTO TABLE temp27.
    mo_layout->table( columns = temp27
                      rows    = lt_row ).
    " 50 points of the symbol are four lines: 50 + 6
    cl_abap_unit_assert=>assert_equals( exp = `106` act = num( mo_layout->y( ) ) ).
    fresh( ).
    CLEAR temp29.
    temp30-name = `NAME`.
    temp30-width = 56.
    temp30-symbology = `qr`.
    temp30-height = 21.
    INSERT temp30 INTO TABLE temp29.
    mo_layout->table( columns = temp29
                      rows    = lt_row ).
    " 21 points are two lines
    cl_abap_unit_assert=>assert_equals( exp = `81` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_barcode_invalid.
    " what the symbology cannot encode is an error, as of a barcode element
    DATA temp31 TYPE ty_t_row.
    DATA temp32 LIKE LINE OF temp31.
    DATA lt_row LIKE temp31.
        DATA temp33 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
        DATA temp34 LIKE LINE OF temp33.
    CLEAR temp31.
    temp32-name = `AB`.
    temp32-qty = 1.
    INSERT temp32 INTO TABLE temp31.
    lt_row = temp31.
    TRY.
        CLEAR temp33.
        temp34-name = `NAME`.
        temp34-width = 100.
        temp34-symbology = `EAN13`.
        INSERT temp34 INTO TABLE temp33.
        mo_layout->table( columns = temp33
                          rows    = lt_row ).
        cl_abap_unit_assert=>fail( `AB is no EAN-13` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD table_cell_wraps.
    " the cell is 94 points wide inside: 15 characters, one word per line
    DATA temp35 TYPE ty_t_row.
    DATA temp36 LIKE LINE OF temp35.
    DATA lt_row LIKE temp35.
    DATA temp37 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp38 LIKE LINE OF temp37.
    DATA lv_content TYPE string.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    CLEAR temp35.
    temp36-name = `aaaaaaaaaa bbbbbbbbbb cccccccccc`.
    temp36-qty = 1.
    INSERT temp36 INTO TABLE temp35.
    lt_row = temp35.
    CLEAR temp37.
    temp38-name = `NAME`.
    temp38-title = ``.
    temp38-width = 100.
    temp38-align = `L`.
    INSERT temp38 INTO TABLE temp37.
    temp38-name = `QTY`.
    temp38-title = ``.
    temp38-width = 50.
    temp38-align = `C`.
    INSERT temp38 INTO TABLE temp37.
    mo_layout->table( columns = temp37
                      rows    = lt_row ).
    " no titles, no header row: one row of three lines
    cl_abap_unit_assert=>assert_equals( exp = `93.5` act = num( mo_layout->y( ) ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp12 = boolc( lv_content CS `50 748.39 100 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    temp13 = boolc( lv_content CS `150 748.39 50 43.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `bbbbbbbbbb` ) ).
    " centred in its column, in the first line of the row
    temp14 = boolc( lv_content CS `BT /F1 10 Tf 172 780.28 Td <31> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp14 ).
  ENDMETHOD.

  METHOD table_page_break.
    " 40 rows of 18.5 fit on a page: the header and 39 rows, then the
    " header again and the other 11
    DATA lt_row TYPE ty_t_row.
      DATA temp39 TYPE ltcl_layout=>ty_s_row.
    DATA temp40 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp41 LIKE LINE OF temp40.
    DO 50 TIMES.
      CLEAR temp39.
      temp39-name = |Row { sy-index }|.
      temp39-qty = sy-index.
      INSERT temp39 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp40.
    temp41-name = `NAME`.
    temp41-title = `Name`.
    temp41-width = 100.
    temp41-align = `L`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `QTY`.
    temp41-title = `Qty`.
    temp41-width = 100.
    temp41-align = `R`.
    INSERT temp41 INTO TABLE temp40.
    mo_layout->table( columns = temp40
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Row 39` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( page = 1
                                                     text = `Row 40` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Row 40` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `272` act = num( mo_layout->y( ) ) ).

    " what follows the table is not a row of it
    mo_layout->page_break( ).
    mo_layout->text( `after` ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( page = 3
                                                     text = `Name` ) ).
  ENDMETHOD.

  METHOD table_by_position.
    " without a name the column takes the component at its position; a
    " name the row does not have is an empty cell
    DATA temp42 TYPE ty_t_row.
    DATA temp43 LIKE LINE OF temp42.
    DATA lt_row LIKE temp42.
    DATA temp44 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp45 LIKE LINE OF temp44.
    CLEAR temp42.
    temp43-name = `Nut`.
    temp43-qty = 7.
    INSERT temp43 INTO TABLE temp42.
    lt_row = temp42.
    CLEAR temp44.
    temp45-name = ``.
    temp45-title = ``.
    temp45-width = 100.
    temp45-align = ``.
    INSERT temp45 INTO TABLE temp44.
    temp45-name = ``.
    temp45-title = ``.
    temp45-width = 100.
    temp45-align = ``.
    INSERT temp45 INTO TABLE temp44.
    temp45-name = `NONE`.
    temp45-title = ``.
    temp45-width = 100.
    temp45-align = ``.
    INSERT temp45 INTO TABLE temp44.
    mo_layout->table( columns = temp44
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Nut` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `7` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` re S` ) ).
  ENDMETHOD.

  METHOD table_header_font.
    DATA lo_bold TYPE REF TO zabaputil_if_util_pdf_font.
    DATA temp46 TYPE ty_t_row.
    DATA temp47 LIKE LINE OF temp46.
    DATA lt_row LIKE temp46.
    DATA temp48 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp49 LIKE LINE OF temp48.
    DATA lv_content TYPE string.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    lo_bold = mo_pdf->font( `Courier-Bold` ).
    CLEAR temp46.
    temp47-name = `Nut`.
    temp47-qty = 7.
    INSERT temp47 INTO TABLE temp46.
    lt_row = temp46.
    CLEAR temp48.
    temp49-name = `NAME`.
    temp49-title = `Name`.
    temp49-width = 100.
    temp49-align = `L`.
    INSERT temp49 INTO TABLE temp48.
    mo_layout->table( columns     = temp48
                      rows        = lt_row
                      header_font = lo_bold ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the bold cut reaches 6.26 above and 1.42 below the baseline
    temp15 = boolc( lv_content CS `BT /F2 10 Tf 53 780.22 Td <4E616D65> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( lv_content CS `BT /F1 10 Tf 53 761.78 Td <4E7574> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp16 ).
  ENDMETHOD.

  METHOD table_without_columns.
    DATA lt_row TYPE ty_t_row.
    DATA lt_column TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp50 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp51 LIKE LINE OF temp50.
    mo_layout->table( columns = lt_column
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).

    " columns and no rows: the header row alone
    CLEAR temp50.
    temp51-name = `NAME`.
    temp51-title = `Name`.
    temp51-width = 100.
    temp51-align = `L`.
    INSERT temp51 INTO TABLE temp50.
    mo_layout->table( columns = temp50
                      rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `68.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_nested_component.
    " a component that is a table is an empty cell, not a dump
    TYPES:
      BEGIN OF ty_s_deep,
        name  TYPE string,
        t_sub TYPE string_table,
      END OF ty_s_deep.
    TYPES temp2 TYPE STANDARD TABLE OF ty_s_deep WITH DEFAULT KEY.
DATA lt_deep TYPE temp2.
    DATA temp52 TYPE ty_s_deep.
    DATA temp1 TYPE string_table.
    DATA temp53 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp54 LIKE LINE OF temp53.
    CLEAR temp52.
    temp52-name = `Nut`.
    CLEAR temp1.
    INSERT `x` INTO TABLE temp1.
    temp52-t_sub = temp1.
    INSERT temp52 INTO TABLE lt_deep.
    CLEAR temp53.
    temp54-name = `NAME`.
    temp54-title = ``.
    temp54-width = 100.
    temp54-align = `L`.
    INSERT temp54 INTO TABLE temp53.
    temp54-name = `T_SUB`.
    temp54-title = ``.
    temp54-width = 100.
    temp54-align = `L`.
    INSERT temp54 INTO TABLE temp53.
    mo_layout->table( columns = temp53
                      rows    = lt_deep ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = mo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD table_from_texts.
    " cells that are texts already; a row with fewer cells than columns
    " has empty ones at its end
    DATA lt_row TYPE zabaputil_cl_util_pdf_layout=>ty_t_text_row.
    DATA temp55 TYPE string_table.
    DATA temp57 TYPE string_table.
    DATA temp59 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp60 LIKE LINE OF temp59.
    DATA lv_content TYPE string.
    DATA temp17 TYPE xsdboolean.
    CLEAR temp55.
    INSERT `Nut` INTO TABLE temp55.
    INSERT `7` INTO TABLE temp55.
    INSERT temp55 INTO TABLE lt_row.
    CLEAR temp57.
    INSERT `Bolt` INTO TABLE temp57.
    INSERT temp57 INTO TABLE lt_row.
    CLEAR temp59.
    temp60-name = ``.
    temp60-title = `Name`.
    temp60-width = 100.
    temp60-align = `L`.
    INSERT temp60 INTO TABLE temp59.
    temp60-name = ``.
    temp60-title = `Qty`.
    temp60-width = 100.
    temp60-align = `R`.
    INSERT temp60 INTO TABLE temp59.
    mo_layout->table_text( columns = temp59
                           rows    = lt_row ).
    cl_abap_unit_assert=>assert_equals( exp = `105.5` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `Bolt` ) ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp17 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 241 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp17 ).
    " header 2, first row 2, second row 1
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD finish_page_numbers.
    DATA lv_content TYPE string.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    mo_layout->set_footer( `{page}/{pages}` ).
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    mo_layout->finish( ).

    " in the middle of the bottom margin, 8 points, centred: three
    " characters are 14.4 wide
    lv_content = mo_pdf->page( 1 )->content( ).
    temp18 = boolc( lv_content CS `BT /F1 8 Tf 290.44 25 Td <312F32> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    lv_content = mo_pdf->page( 2 )->content( ).
    temp19 = boolc( lv_content CS `BT /F1 8 Tf 290.44 25 Td <322F32> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp19 ).
  ENDMETHOD.

  METHOD finish_header.
    DATA lv_content TYPE string.
    DATA temp20 TYPE xsdboolean.
    mo_layout->set_header( val   = `Page {page}`
                           align = `r`
                           size  = 10 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    " in the middle of the top margin, ending at the right margin: six
    " characters are 36 wide
    lv_content = mo_pdf->page( 1 )->content( ).
    temp20 = boolc( lv_content CS `BT /F1 10 Tf 509.28 816.89 Td <506167652031> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp20 ).
  ENDMETHOD.

  METHOD finish_once.
    mo_layout->set_footer( `x` ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    mo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 1
                                                     text = `x` ) ).
  ENDMETHOD.

  METHOD finish_nothing_to_do.
    " no header, no footer, not even a font: nothing happens
    DATA lo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = mo_pdf.
    lo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).

    " a footer needs a font
    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = mo_pdf.
    lo_layout->set_footer( `x` ).
    lo_layout->page( ).
    TRY.
        lo_layout->finish( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD table_total.
    DATA temp61 TYPE ty_t_row.
    DATA temp62 LIKE LINE OF temp61.
    DATA lt_row LIKE temp61.
    DATA temp63 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp64 LIKE LINE OF temp63.
    DATA temp3 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp1 TYPE string_table.
    DATA temp65 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp66 LIKE LINE OF temp65.
    DATA temp4 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp6 TYPE string_table.
    DATA temp67 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp68 LIKE LINE OF temp67.
    DATA temp5 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp8 TYPE string_table.
    CLEAR temp61.
    temp62-name = `Nut`.
    temp62-qty = 7.
    INSERT temp62 INTO TABLE temp61.
    temp62-name = `Bolt`.
    temp62-qty = 12.
    INSERT temp62 INTO TABLE temp61.
    lt_row = temp61.
    CLEAR temp63.
    temp64-name = `NAME`.
    temp64-title = `Name`.
    temp64-width = 100.
    temp64-align = `L`.
    INSERT temp64 INTO TABLE temp63.
    temp64-name = `QTY`.
    temp64-title = `Qty`.
    temp64-width = 100.
    temp64-align = `R`.
    INSERT temp64 INTO TABLE temp63.
    CLEAR temp3.
    CLEAR temp1.
    INSERT `qty` INTO TABLE temp1.
    temp3-t_sum = temp1.
    mo_layout->table( columns = temp63
                      rows    = lt_row
                      options = temp3 ).
    " the header, two rows and the total: four rows of 18.5
    cl_abap_unit_assert=>assert_equals( exp = `124` act = num( mo_layout->y( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Total` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `19` ) ).

    " a text of its own
    fresh( ).
    CLEAR temp65.
    temp66-name = `NAME`.
    temp66-title = `Name`.
    temp66-width = 100.
    temp66-align = `L`.
    INSERT temp66 INTO TABLE temp65.
    temp66-name = `QTY`.
    temp66-title = `Qty`.
    temp66-width = 100.
    temp66-align = `R`.
    INSERT temp66 INTO TABLE temp65.
    CLEAR temp4.
    CLEAR temp6.
    INSERT `QTY` INTO TABLE temp6.
    temp4-t_sum = temp6.
    temp4-total_text = `Summe`.
    mo_layout->table( columns = temp65
                      rows    = lt_row
                      options = temp4 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Summe` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Total` ) ).

    " nothing to add up, no total
    fresh( ).
    CLEAR temp67.
    temp68-name = `NAME`.
    temp68-title = `Name`.
    temp68-width = 100.
    temp68-align = `L`.
    INSERT temp68 INTO TABLE temp67.
    CLEAR temp5.
    CLEAR temp8.
    INSERT `QTY` INTO TABLE temp8.
    temp5-t_sum = temp8.
    mo_layout->table( columns = temp67
                      rows    = lt_row
                      options = temp5 ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `Total` ) ).
  ENDMETHOD.

  METHOD table_subtotal.
    DATA temp69 TYPE ty_t_row.
    DATA temp70 LIKE LINE OF temp69.
    DATA lt_row LIKE temp69.
    DATA temp71 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp72 LIKE LINE OF temp71.
    DATA temp6 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp10 TYPE string_table.
    CLEAR temp69.
    temp70-name = `Nut`.
    temp70-qty = 1.
    INSERT temp70 INTO TABLE temp69.
    temp70-name = `Nut`.
    temp70-qty = 2.
    INSERT temp70 INTO TABLE temp69.
    temp70-name = `Bolt`.
    temp70-qty = 5.
    INSERT temp70 INTO TABLE temp69.
    lt_row = temp69.
    CLEAR temp71.
    temp72-name = `NAME`.
    temp72-title = `Name`.
    temp72-width = 100.
    temp72-align = `L`.
    INSERT temp72 INTO TABLE temp71.
    temp72-name = `QTY`.
    temp72-title = `Qty`.
    temp72-width = 100.
    temp72-align = `R`.
    INSERT temp72 INTO TABLE temp71.
    CLEAR temp6.
    CLEAR temp10.
    INSERT `QTY` INTO TABLE temp10.
    temp6-t_sum = temp10.
    temp6-group = `name`.
    mo_layout->table( columns = temp71
                      rows    = lt_row
                      options = temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = shown( page = 1 text = `Subtotal` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `3` ) ).
    " the subtotal of Bolt and its row
    cl_abap_unit_assert=>assert_equals( exp = 2 act = shown( page = 1 text = `5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `8` ) ).
    " the header, three rows, two subtotals and the total
    cl_abap_unit_assert=>assert_equals( exp = `179.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_carry_over.
    " the rows of a page leave room for the carry-over: 38 rows below the
    " header, then the sum of 1 to 38 carried to the next page
    DATA lt_row TYPE ty_t_row.
      DATA temp73 TYPE ltcl_layout=>ty_s_row.
    DATA temp74 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp75 LIKE LINE OF temp74.
    DATA temp7 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp12 TYPE string_table.
    DATA temp21 TYPE xsdboolean.
    DO 50 TIMES.
      CLEAR temp73.
      temp73-name = |Row { sy-index }|.
      temp73-qty = sy-index.
      INSERT temp73 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp74.
    temp75-name = `NAME`.
    temp75-title = `Name`.
    temp75-width = 100.
    temp75-align = `L`.
    INSERT temp75 INTO TABLE temp74.
    temp75-name = `QTY`.
    temp75-title = `Qty`.
    temp75-width = 100.
    temp75-align = `R`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp7.
    CLEAR temp12.
    INSERT `QTY` INTO TABLE temp12.
    temp7-t_sum = temp12.
    temp7-carry = abap_true.
    mo_layout->table( columns = temp74
                      rows    = lt_row
                      options = temp7 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Row 38` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `Carried forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `741` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Brought forward` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `741` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `Row 39` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `1275` ) ).
    " the carry-over is below the last row, above the bottom margin
    temp21 = boolc( mo_pdf->page( 1 )->content( ) CS `50 51.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true(
        temp21 ).
  ENDMETHOD.

  METHOD table_row_higher_page.
    " 80 words of ten characters, one per line: 1000 points, more than a
    " page. 58 lines fit on the first page, 22 go on on the second
    DATA lv_name TYPE string.
    DATA temp76 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp77 LIKE LINE OF temp76.
    DATA temp8 TYPE ty_t_row.
    DATA temp9 LIKE LINE OF temp8.
    DO 80 TIMES.
      lv_name = |{ lv_name } aaaaaaaaaa|.
    ENDDO.
    CLEAR temp76.
    temp77-name = `NAME`.
    temp77-title = ``.
    temp77-width = 100.
    temp77-align = `L`.
    INSERT temp77 INTO TABLE temp76.
    CLEAR temp8.
    temp9-name = lv_name.
    INSERT temp9 INTO TABLE temp8.
    mo_layout->table( columns = temp76
                      rows    = temp8 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 58 act = shown( page = 1 text = `aaaaaaaaaa` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 22 act = shown( page = 2 text = `aaaaaaaaaa` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `331` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD table_zebra.
    DATA temp78 TYPE ty_t_row.
    DATA temp79 LIKE LINE OF temp78.
    DATA lt_row LIKE temp78.
    DATA temp80 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp81 LIKE LINE OF temp80.
    DATA temp10 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp22 TYPE xsdboolean.
    CLEAR temp78.
    temp79-name = `A`.
    INSERT temp79 INTO TABLE temp78.
    temp79-name = `B`.
    INSERT temp79 INTO TABLE temp78.
    temp79-name = `C`.
    INSERT temp79 INTO TABLE temp78.
    lt_row = temp78.
    CLEAR temp80.
    temp81-name = `NAME`.
    temp81-title = `Name`.
    temp81-width = 100.
    temp81-align = `L`.
    INSERT temp81 INTO TABLE temp80.
    CLEAR temp10.
    temp10-zebra = `CCCCCC`.
    mo_layout->table( columns = temp80
                      rows    = lt_row
                      options = temp10 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the second row is filled, the first and the third are not
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `0.8 0.8 0.8 rg` ) ).
    temp22 = boolc( lv_content CS |0.8 0.8 0.8 rg\n50 736.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `re S` ) ).
  ENDMETHOD.

  METHOD table_border_none.
    DATA temp82 TYPE ty_t_row.
    DATA temp83 LIKE LINE OF temp82.
    DATA lt_row LIKE temp82.
    DATA temp84 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp85 LIKE LINE OF temp84.
    DATA temp11 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp23 TYPE xsdboolean.
    CLEAR temp82.
    temp83-name = `A`.
    INSERT temp83 INTO TABLE temp82.
    temp83-name = `B`.
    INSERT temp83 INTO TABLE temp82.
    lt_row = temp82.
    CLEAR temp84.
    temp85-name = `NAME`.
    temp85-title = `Name`.
    temp85-width = 100.
    temp85-align = `L`.
    INSERT temp85 INTO TABLE temp84.
    CLEAR temp11.
    temp11-border = `none`.
    temp11-zebra = `CCCCCC`.
    temp11-header_fill = `FFFFFF`.
    mo_layout->table( columns = temp84
                      rows    = lt_row
                      options = temp11 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " filled without an outline, no lines at all
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re S` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = lv_content sub = `re f` ) ).
    temp23 = boolc( lv_content CS |1 1 1 rg\n50 773.39 100 18.5 re f| ).
    cl_abap_unit_assert=>assert_true( temp23 ).
  ENDMETHOD.

  METHOD table_border_rows.
    DATA temp86 TYPE ty_t_row.
    DATA temp87 LIKE LINE OF temp86.
    DATA lt_row LIKE temp86.
    DATA temp88 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp89 LIKE LINE OF temp88.
    DATA temp12 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    DATA temp26 TYPE xsdboolean.
    CLEAR temp86.
    temp87-name = `A`.
    INSERT temp87 INTO TABLE temp86.
    temp87-name = `B`.
    INSERT temp87 INTO TABLE temp86.
    lt_row = temp86.
    CLEAR temp88.
    temp89-name = `NAME`.
    temp89-title = ``.
    temp89-width = 100.
    temp89-align = `L`.
    INSERT temp89 INTO TABLE temp88.
    CLEAR temp12.
    temp12-border = zabaputil_cl_util_pdf_layout=>cs_border-rows.
    temp12-border_color = `FF0000`.
    mo_layout->table( columns = temp88
                      rows    = lt_row
                      options = temp12 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " a red line below each row, no cells
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = lv_content sub = `re S` ) ).
    temp24 = boolc( lv_content CS `1 0 0 RG` ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    temp25 = boolc( lv_content CS `50 773.39 m 150 773.39 l S` ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    temp26 = boolc( lv_content CS `50 754.89 m 150 754.89 l S` ).
    cl_abap_unit_assert=>assert_true( temp26 ).
  ENDMETHOD.

  METHOD area_lines_and_parts.
    DATA temp90 TYPE zabaputil_cl_util_pdf_layout=>ty_s_area.
    DATA lv_content TYPE string.
    DATA temp27 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
    DATA temp29 TYPE xsdboolean.
    CLEAR temp90.
    temp90-left = |A\nB|.
    temp90-right = `C{page}`.
    mo_layout->set_header_area( temp90 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    " 8 points, a line every 10: two lines around the middle of the top
    " margin, at 20 and 30 from the top; one line in the middle at 25
    lv_content = mo_pdf->page( 1 )->content( ).
    temp27 = boolc( lv_content CS `BT /F1 8 Tf 50 821.89 Td <41> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    temp28 = boolc( lv_content CS `BT /F1 8 Tf 50 811.89 Td <42> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp28 ).
    temp29 = boolc( lv_content CS `BT /F1 8 Tf 535.68 816.89 Td <4331> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp29 ).
  ENDMETHOD.

  METHOD area_first_page.
    DATA temp91 TYPE zabaputil_cl_util_pdf_layout=>ty_s_area.
    DATA temp92 TYPE zabaputil_cl_util_pdf_layout=>ty_s_area.
    DATA temp93 TYPE zabaputil_cl_util_pdf_layout=>ty_s_area.
    CLEAR temp91.
    temp91-center = `other`.
    mo_layout->set_footer_area( temp91 ).
    CLEAR temp92.
    temp92-center = `first`.
    mo_layout->set_footer_area( val        = temp92
                                first_page = abap_true ).
    mo_layout->set_header( `header` ).
    " the first page without a header
    CLEAR temp93.
    mo_layout->set_header_area( val        = temp93
                                first_page = abap_true ).
    mo_layout->text( `a` ).
    mo_layout->page_break( ).
    mo_layout->text( `b` ).
    mo_layout->finish( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `other` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 1 text = `header` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( page = 2 text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `other` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = `header` ) ).
  ENDMETHOD.

  METHOD area_image.
    " a PNG of 2 x 2 pixels, 20 high: 20 wide, at the right margin, centred
    " in the top margin - from 15 to 35 from the top
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA temp94 TYPE zabaputil_cl_util_pdf_layout=>ty_s_area.
    DATA temp30 TYPE xsdboolean.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    CLEAR temp94.
    temp94-image = mo_pdf->image( lv_png ).
    temp94-image_align = `R`.
    temp94-image_h = 20.
    mo_layout->set_header_area( temp94 ).
    mo_layout->text( `a` ).
    mo_layout->finish( ).
    temp30 = boolc( mo_pdf->page( 1 )->content( ) CS `q 20 0 0 20 525.28 806.89 cm /I1 Do Q` ).
    cl_abap_unit_assert=>assert_true(
        temp30 ).
  ENDMETHOD.

  METHOD markup_wraps.
    " the blanks between the words keep their style; a line is markup of
    " its own
    DATA temp95 TYPE string_table.
    DATA temp97 TYPE string_table.
    DATA temp99 TYPE string_table.
    CLEAR temp95.
    INSERT `a <b>bold</b> c` INTO TABLE temp95.
    cl_abap_unit_assert=>assert_equals(
        exp = temp95
        act = mo_layout->wrap_markup( val   = `a <b>bold</b> c`
                                      width = 500 ) ).
    " ten characters a line - Courier-Bold is as wide as Courier
    CLEAR temp97.
    INSERT `<b>aaaa</b> bbbb` INTO TABLE temp97.
    INSERT `<i>cc</i>cc` INTO TABLE temp97.
    cl_abap_unit_assert=>assert_equals(
        exp = temp97
        act = mo_layout->wrap_markup( val   = `<b>aaaa</b> bbbb <i>cc</i>cc`
                                      width = 60 ) ).
    " nested, and a colour inside of it
    CLEAR temp99.
    INSERT `<b>x</b><b><i>y</i></b><color=FF0000><b><u>z</u></b></color>` INTO TABLE temp99.
    cl_abap_unit_assert=>assert_equals(
        exp = temp99
        act = mo_layout->wrap_markup( val   = `<B>x<i>y</i><color=ff0000><u>z</u></color></b>`
                                      width = 500 ) ).
  ENDMETHOD.

  METHOD markup_plain_brackets.
    " a < that opens no markup is a <, a tag that is never closed lasts to
    " the end
    DATA temp101 TYPE string_table.
    DATA temp103 TYPE string_table.
    CLEAR temp101.
    INSERT `a < b <x> c<d` INTO TABLE temp101.
    cl_abap_unit_assert=>assert_equals(
        exp = temp101
        act = mo_layout->wrap_markup( val   = `a < b <x> c<d`
                                      width = 500 ) ).
    CLEAR temp103.
    INSERT `<u>open</u>` INTO TABLE temp103.
    cl_abap_unit_assert=>assert_equals(
        exp = temp103
        act = mo_layout->wrap_markup( val   = `<u>open`
                                      width = 500 ) ).
  ENDMETHOD.

  METHOD markup_fonts_and_lines.
    DATA lv_content TYPE string.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    DATA temp33 TYPE xsdboolean.
    DATA temp34 TYPE xsdboolean.
    mo_layout->rich_text( `x <b>y</b> <u>u</u> <color=FF0000>r</color>` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    " the bold cut of Courier is the second font of the document
    temp31 = boolc( lv_content CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `x ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp31 ).
    temp32 = boolc( lv_content CS |BT /F2 10 Tf 62 783.28 Td { mo_font->encode( `y` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp32 ).
    " underlined: a line a point below the baseline, from 74 to 80
    temp33 = boolc( lv_content CS `74 782.28 m 80 782.28 l S` ).
    cl_abap_unit_assert=>assert_true( temp33 ).
    temp34 = boolc( lv_content CS |q 1 0 0 rg BT /F1 10 Tf 86 783.28 Td { mo_font->encode( `r` ) } Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp34 ).
    cl_abap_unit_assert=>assert_equals( exp = `62.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD markup_font_styles.
    DATA temp35 TYPE xsdboolean.
    " a cut of its own: here Times-Roman for the bold text
    mo_layout->set_font_styles( bold = mo_pdf->font( `Times-Roman` ) ).
    mo_layout->rich_text( `<b>t</b>` ).
    temp35 = boolc( mo_pdf->page( 1 )->content( ) CS `/F2 10 Tf` ).
    cl_abap_unit_assert=>assert_true( temp35 ).
    cl_abap_unit_assert=>assert_equals( exp = `Times-Roman`
                                        act = zabaputil_cl_util_pdf_font_std=>styled( name   = `Times-BoldItalic`
                                                                                 bold   = abap_false
                                                                                 italic = abap_false ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica-BoldOblique`
                                        act = zabaputil_cl_util_pdf_font_std=>styled( name   = `Helvetica`
                                                                                 bold   = abap_true
                                                                                 italic = abap_true ) ).
  ENDMETHOD.

  METHOD words.
    DATA lv_number TYPE n LENGTH 2.
    DO val TIMES.
      lv_number = from + sy-index - 1.
      result = |{ result } aa{ lv_number }|.
    ENDDO.
    result = condense( result ).
  ENDMETHOD.

  METHOD justified.
    DATA lv_content TYPE string.
    DATA temp36 TYPE xsdboolean.
    DATA temp37 TYPE xsdboolean.
    DATA temp38 TYPE xsdboolean.
    " 16 words of 24 points on the first line leave 111.28 points for 15
    " gaps: the last word ends at the right margin. The last line of the
    " paragraph is not stretched
    mo_layout->text( val   = words( 20 )
                     align = `J` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp36 = boolc( lv_content CS |50 783.28 Td { mo_font->encode( `aa01` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp36 ).
    temp37 = boolc( lv_content CS |521.28 783.28 Td { mo_font->encode( `aa16` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp37 ).
    temp38 = boolc( lv_content CS |50 770.78 Td { mo_font->encode( `aa17 aa18 aa19 aa20` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp38 ).
  ENDMETHOD.

  METHOD justified_markup.
    DATA lv_content TYPE string.
    DATA temp39 TYPE xsdboolean.
    mo_layout->rich_text( val   = |<b>{ words( 20 ) }</b>|
                          align = `j` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp39 = boolc( lv_content CS |/F2 10 Tf 521.28 783.28 Td { mo_font->encode( `aa16` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp39 ).
  ENDMETHOD.

  METHOD paragraph_spacing.
    " nothing before the first paragraph at the top of the page: 12.5 + 5,
    " then 10 + 12.5 + 5
    mo_layout->set_paragraph_spacing( before = 10
                                      after  = 5 ).
    mo_layout->text( |a\nb| ).
    cl_abap_unit_assert=>assert_equals( exp = `95` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD keep_lines_orphan.
    " one line is left on the page; a paragraph of three lines does not
    " leave one of them there
    mo_layout->set_keep_lines( min = 2 ).
    mo_layout->set_y( `776.89` ).
    mo_layout->text( words( 48 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = mo_pdf->page( 1 )->content( ) sub = `Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `87.5` act = num( mo_layout->y( ) ) ).
  ENDMETHOD.

  METHOD keep_lines_widow.
    " three lines are left; the fourth would be alone on the next page, so
    " the third goes along. Two lines left would leave the first one alone:
    " then the whole paragraph goes
    mo_layout->set_keep_lines( min = 2 ).
    mo_layout->set_y( `751.89` ).
    mo_layout->text( words( 64 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( 16 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( val = 16 from = 17 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( val = 16 from = 33 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( val = 16 from = 49 ) ) ).

    " without the rule, three lines here and one there
    fresh( ).
    mo_layout->set_y( `751.89` ).
    mo_layout->text( words( 64 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 1 text = words( val = 16 from = 33 ) ) ).
  ENDMETHOD.

  METHOD keep_lines_together.
    mo_layout->set_keep_lines( min      = 1
                               together = abap_true ).
    mo_layout->set_y( `764.39` ).
    mo_layout->text( words( 48 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = mo_pdf->page( 1 )->content( ) sub = `Tj` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( page = 2 text = words( 16 ) ) ).
  ENDMETHOD.

  METHOD tagged_paragraphs.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    " every paragraph is an element: a heading when it is asked for, an
    " empty line is nothing
    mo_pdf->set_pdfua( ).
    mo_layout->text( val = `Title`
                     tag = `H1` ).
    mo_layout->text( |one\n\ntwo| ).
    lo_struct = mo_pdf->structure( ).
    cl_abap_unit_assert=>assert_equals( exp = `H1` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 4 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 5 ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |/H1 << /MCID 0 >> BDC\nBT /F1 10 Tf 50 783.28 Td { mo_font->encode( `Title` ) } Tj ET\nEMC\n| &&
              |/P << /MCID 1 >> BDC\nBT /F1 10 Tf 50 770.78 Td { mo_font->encode( `one` ) } Tj ET\nEMC\n| &&
              |/P << /MCID 2 >> BDC\nBT /F1 10 Tf 50 745.78 Td { mo_font->encode( `two` ) } Tj ET\nEMC|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD tagged_over_pages.
    " a paragraph of 60 lines: one element, marked once on each page
    DATA lv_text TYPE string.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    mo_pdf->set_pdfua( ).
    DO 60 TIMES.
      " 82 characters a line: every word is a line
      lv_text = |{ lv_text }{ repeat( val = `x`
                                     occ = 80 ) } |.
    ENDDO.
    mo_layout->text( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    lv_first = mo_pdf->page( 1 )->content( ).
    lv_second = mo_pdf->page( 2 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_first
                                                     sub = `/P << /MCID 0 >> BDC` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_first
                                                     sub = `EMC` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 59
                                        act = count( val = lv_first
                                                     sub = ` Tj ET` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_second
                                                     sub = `/P << /MCID 0 >> BDC` ) ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 ) ).
  ENDMETHOD.

  METHOD tagged_table.
    DATA temp105 TYPE ty_t_row.
    DATA temp106 LIKE LINE OF temp105.
    DATA lt_row LIKE temp105.
    DATA temp107 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp108 LIKE LINE OF temp107.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA temp109 TYPE string_table.
    DATA lt_tag LIKE temp109.
    DATA lv_tag LIKE LINE OF lt_tag.
    DATA lv_content TYPE string.
    DATA temp40 TYPE xsdboolean.
    " a table, its rows, the cells of the header row as headers of their
    " columns; the lines and the grey of the cells are artifacts
    mo_pdf->set_pdfua( ).
    CLEAR temp105.
    temp106-name = `Nut`.
    temp106-qty = 7.
    INSERT temp106 INTO TABLE temp105.
    lt_row = temp105.
    CLEAR temp107.
    temp108-name = `NAME`.
    temp108-title = `Name`.
    temp108-width = 100.
    temp108-align = `L`.
    INSERT temp108 INTO TABLE temp107.
    temp108-name = `QTY`.
    temp108-title = ``.
    temp108-width = 0.
    temp108-align = `R`.
    INSERT temp108 INTO TABLE temp107.
    mo_layout->table( columns = temp107
                      rows    = lt_row ).
    mo_layout->text( `after` ).
    lo_struct = mo_pdf->structure( ).
    CLEAR temp109.
    INSERT `Document` INTO TABLE temp109.
    INSERT `Table` INTO TABLE temp109.
    INSERT `TR` INTO TABLE temp109.
    INSERT `TH` INTO TABLE temp109.
    INSERT `TH` INTO TABLE temp109.
    INSERT `TR` INTO TABLE temp109.
    INSERT `TD` INTO TABLE temp109.
    INSERT `TD` INTO TABLE temp109.
    INSERT `P` INTO TABLE temp109.
    lt_tag = temp109.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    lv_content = mo_pdf->page( 1 )->content( ).
    " a header cell without a title has no content, the others one each
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_content
                                                     sub = `/TH << /MCID ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_content
                                                     sub = `/TD << /MCID ` ) ).
    temp40 = boolc( lv_content CS |/Artifact BMC\n50 773.39 100 18.5 re B\nEMC\n/TH << /MCID 0 >> BDC| ).
    cl_abap_unit_assert=>assert_true( temp40 ).
    " as many marks as ends, nothing drawn outside of them
    cl_abap_unit_assert=>assert_equals( exp = count( val = lv_content
                                                     sub = `EMC` )
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) + count( val = lv_content
                                                                             sub = ` BMC` ) ).
  ENDMETHOD.

  METHOD tagged_table_repeats.
    " the header row a page break repeats is read once: on the next page
    " it is an artifact, as the rows of a carry-over are
    DATA lt_row TYPE ty_t_row.
      DATA temp111 TYPE ltcl_layout=>ty_s_row.
    DATA temp112 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp113 LIKE LINE OF temp112.
    DATA temp13 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp14 TYPE string_table.
    DATA lv_first TYPE string.
    DATA lv_second TYPE string.
    mo_pdf->set_pdfua( ).
    DO 50 TIMES.
      CLEAR temp111.
      temp111-name = |Row { sy-index }|.
      temp111-qty = sy-index.
      INSERT temp111 INTO TABLE lt_row.
    ENDDO.
    CLEAR temp112.
    CLEAR temp113.
    temp113-name = `NAME`.
    temp113-title = `Name`.
    temp113-width = 100.
    INSERT temp113 INTO TABLE temp112.
    CLEAR temp113.
    temp113-name = `QTY`.
    temp113-title = `Qty`.
    temp113-width = 100.
    temp113-align = `R`.
    INSERT temp113 INTO TABLE temp112.
    CLEAR temp13.
    CLEAR temp14.
    INSERT `QTY` INTO TABLE temp14.
    temp13-t_sum = temp14.
    temp13-carry = abap_true.
    mo_layout->table( columns = temp112
                      rows    = lt_row
                      options = temp13 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    lv_first = mo_pdf->page( 1 )->content( ).
    lv_second = mo_pdf->page( 2 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_first
                                                     sub = `/TH << /MCID ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lv_second
                                                     sub = `/TH << /MCID ` ) ).
    " the header and the carry-over are drawn on the second page all the same
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( page = 2
                                                     text = `Brought forward` ) ).
    " 50 rows and the total, two cells each, over both pages
    cl_abap_unit_assert=>assert_equals( exp = 102
                                        act = count( val = lv_first
                                                     sub = `/TD << /MCID ` ) + count( val = lv_second
                                                                                      sub = `/TD << /MCID ` ) ).
    " one table, one header row, 50 rows, the total: the last element is its last cell
    cl_abap_unit_assert=>assert_equals( exp = `TD` act = mo_pdf->structure( )->tag( 2 + 3 + 51 * 3 ) ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 + 3 + 51 * 3 ) ).
  ENDMETHOD.

  METHOD tagged_margins.
    DATA lv_content TYPE string.
    DATA temp41 TYPE xsdboolean.
    " header and footer are on every page and read on none
    mo_pdf->set_pdfua( ).
    mo_layout->text( `body` ).
    mo_layout->set_header( `head` ).
    mo_layout->set_footer( `Page {page}` ).
    mo_layout->finish( ).
    lv_content = mo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) ).
    temp41 = boolc( lv_content CS |EMC\n/Artifact BMC\nBT /F1 8 Tf| ).
    cl_abap_unit_assert=>assert_true( temp41 ).
    cl_abap_unit_assert=>assert_initial( mo_pdf->structure( )->tag( 3 ) ).
  ENDMETHOD.

  METHOD right_to_left_lines.
    " a paragraph that starts with a Hebrew letter: every line of it runs
    " from right to left, also one that starts with a Latin word - a
    " mark in front of the line says so
    DATA lv_alef TYPE string.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp114> LIKE LINE OF lt_line.
    DATA temp115 LIKE sy-tabix.
    FIELD-SYMBOLS <temp116> LIKE LINE OF lt_line.
    DATA temp117 LIKE sy-tabix.
    FIELD-SYMBOLS <temp118> LIKE LINE OF lt_line.
    DATA temp119 LIKE sy-tabix.
    lv_alef = zabaputil_cl_util_pdf_font_std=>char( 1488 ).
    lt_line = mo_layout->wrap( val   = |{ lv_alef } aa bb|
                                     width = 30 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_line ) ).
    temp115 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp114>.
    sy-tabix = temp115.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabaputil_cl_util_pdf_bidi=>mark( ) }{ lv_alef } aa|
                                        act = <temp114> ).
    temp117 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp116>.
    sy-tabix = temp117.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabaputil_cl_util_pdf_bidi=>mark( ) }bb|
                                        act = <temp116> ).
    " a paragraph from left to right with a Hebrew word in it has none
    lt_line = mo_layout->wrap( val   = |aa { lv_alef } bb|
                               width = 30 ).
    temp119 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp118>.
    sy-tabix = temp119.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |aa { lv_alef }|
                                        act = <temp118> ).
    " drawn, the mark is gone and the line is turned: aa stands before
    " the letter, which Courier writes as a question mark
    mo_layout->text( val   = |{ lv_alef } aa|
                     align = `R` ).
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 521.28 783.28 Td <6161203F> Tj ET|
                                        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD right_to_left_justified.
    " justified: the words of a line from right to left are spread in the
    " order they are drawn in, the last line of the paragraph ends at the
    " right margin. 82 characters fit into a line
    DATA lv_alef TYPE string.
    DATA lv_word TYPE string.
    DATA lv_content TYPE string.
    TYPES temp3 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_show TYPE temp3.
    FIELD-SYMBOLS <temp120> LIKE LINE OF lt_show.
    DATA temp121 LIKE sy-tabix.
    FIELD-SYMBOLS <temp122> LIKE LINE OF lt_show.
    DATA temp123 LIKE sy-tabix.
    FIELD-SYMBOLS <temp124> LIKE LINE OF lt_show.
    DATA temp125 LIKE sy-tabix.
    lv_alef = zabaputil_cl_util_pdf_font_std=>char( 1488 ).
    lv_word = repeat( val = `x`
                            occ = 40 ).
    mo_layout->text( val   = |{ lv_alef } { lv_word } { lv_word } end|
                     align = `J` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    SPLIT lv_content AT |\n| INTO TABLE lt_show.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_show ) ).
    " the first line: the long word at the left margin, the letter - a
    " question mark in Courier - at the right one
    temp121 = sy-tabix.
    READ TABLE lt_show INDEX 1 ASSIGNING <temp120>.
    sy-tabix = temp121.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( lv_word ) } Tj ET|
                                        act = <temp120> ).
    temp123 = sy-tabix.
    READ TABLE lt_show INDEX 2 ASSIGNING <temp122>.
    sy-tabix = temp123.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 539.28 783.28 Td <3F> Tj ET|
                                        act = <temp122> ).
    " the last line: 44 characters that end at 545.28
    temp125 = sy-tabix.
    READ TABLE lt_show INDEX 3 ASSIGNING <temp124>.
    sy-tabix = temp125.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 281.28 770.78 Td { mo_font->encode( |{ lv_word } end| ) } Tj ET|
                                        act = <temp124> ).
  ENDMETHOD.

  METHOD markup_escaped_bracket.
    " <lt> is a < of the text: what follows it is no tag. A line the
    " layout hands back writes it so where it would be one
    DATA temp126 TYPE string_table.
    DATA lv_content TYPE string.
    DATA temp42 TYPE xsdboolean.
    DATA temp43 TYPE xsdboolean.
    CLEAR temp126.
    INSERT `<lt>b> is <b>bold</b>` INTO TABLE temp126.
    cl_abap_unit_assert=>assert_equals(
        exp = temp126
        act = mo_layout->wrap_markup( val   = `<lt>b> is <b>bold</b>`
                                      width = 500 ) ).
    mo_layout->rich_text( `<lt>b> is <b>bold</b>` ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp42 = boolc( lv_content CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `<b> is ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp42 ).
    temp43 = boolc( lv_content CS |BT /F2 10 Tf 92 783.28 Td { mo_font->encode( `bold` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp43 ).
  ENDMETHOD.

  METHOD table_right_to_left.
    " the first column ends at the right margin, the second one stands
    " left of it; a column without an alignment ends at its right edge
    DATA temp128 TYPE ty_t_row.
    DATA temp129 LIKE LINE OF temp128.
    DATA lt_row LIKE temp128.
    DATA temp130 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp131 LIKE LINE OF temp130.
    DATA temp14 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA lv_content TYPE string.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    DATA temp46 TYPE xsdboolean.
    DATA temp47 TYPE xsdboolean.
    DATA temp48 TYPE xsdboolean.
    DATA temp132 TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA temp133 LIKE LINE OF temp132.
    DATA temp15 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.
    DATA temp49 TYPE xsdboolean.
    DATA temp50 TYPE xsdboolean.
    CLEAR temp128.
    temp129-name = `Nut`.
    temp129-qty = 7.
    INSERT temp129 INTO TABLE temp128.
    lt_row = temp128.
    CLEAR temp130.
    CLEAR temp131.
    temp131-name = `NAME`.
    temp131-title = `Name`.
    temp131-width = 100.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-name = `QTY`.
    temp131-title = `Qty`.
    temp131-width = 0.
    temp131-align = `L`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp14.
    temp14-rtl = abap_true.
    mo_layout->table( columns = temp130
                      rows    = lt_row
                      options = temp14 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp44 = boolc( lv_content CS |0.91 0.91 0.91 rg\n445.28 773.39 100 18.5 re B| ).
    cl_abap_unit_assert=>assert_true( temp44 ).
    temp45 = boolc( lv_content CS `50 773.39 395.28 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    temp46 = boolc( lv_content CS `445.28 754.89 100 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp46 ).
    " `Nut` is 18 wide and ends three points before the line at 545.28
    temp47 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 524.28 761.78 Td <4E7574> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp47 ).
    temp48 = boolc( lv_content CS `q 0 0 0 rg BT /F1 10 Tf 53 761.78 Td <37> Tj ET Q` ).
    cl_abap_unit_assert=>assert_true(
        temp48 ).

    " a table that is narrower than the page stands at the right margin,
    " and so does the line below its rows
    fresh( ).
    CLEAR temp132.
    temp133-name = `NAME`.
    temp133-width = 100.
    INSERT temp133 INTO TABLE temp132.
    temp133-name = `QTY`.
    temp133-width = 100.
    INSERT temp133 INTO TABLE temp132.
    CLEAR temp15.
    temp15-rtl = abap_true.
    temp15-border = zabaputil_cl_util_pdf_layout=>cs_border-rows.
    mo_layout->table( columns = temp132
                      rows    = lt_row
                      options = temp15 ).
    lv_content = mo_pdf->page( 1 )->content( ).
    temp49 = boolc( lv_content CS `345.28 773.39 m 545.28 773.39 l S` ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    temp50 = boolc( lv_content CS |BT /F1 10 Tf 436.28 780.28 Td <37> Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp50 ).
  ENDMETHOD.

  METHOD indent_moves_the_margin.
    mo_layout->indent( 20 ).
    cl_abap_unit_assert=>assert_equals( exp = `70` act = num( mo_layout->margin_left( ) ) ).
    mo_layout->text( `a` ).
    mo_layout->indent( -20 ).
    mo_layout->text( `b` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 70 783.28 Td <61> Tj ET\nBT /F1 10 Tf 50 770.78 Td <62> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD right_to_left_markup.
    " a line with markup is put into the order it is drawn in as a whole:
    " the bold word of a line from right to left stands at the left, the
    " Hebrew letter - a question mark in Courier - at the right margin
    DATA lv_alef TYPE string.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp134> LIKE LINE OF lt_line.
    DATA temp135 LIKE sy-tabix.
    lv_alef = zabaputil_cl_util_pdf_font_std=>char( 1488 ).
    mo_layout->rich_text( val   = |{ lv_alef } <b>ab</b>|
                          align = `R` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F2 10 Tf 521.28 783.28 Td { mo_font->encode( `ab` ) } Tj ET\n| &&
              |BT /F1 10 Tf 533.28 783.28 Td <203F> Tj ET|
        act = mo_pdf->page( 1 )->content( ) ).
    " the lines of such a paragraph carry the mark of its direction
    lt_line = mo_layout->wrap_markup( val   = |{ lv_alef } <b>ab</b>|
                                            width = 500 ).
    temp135 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp134>.
    sy-tabix = temp135.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |{ zabaputil_cl_util_pdf_bidi=>mark( ) }{ lv_alef } <b>ab</b>|
                                        act = <temp134> ).
    " the right margin moves like the left one
    fresh( ).
    mo_layout->indent( val   = 20
                       right = abap_true ).
    mo_layout->text( val   = `ab`
                     align = `R` ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 513.28 783.28 Td <6162> Tj ET`
                                        act = mo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `50` act = num( mo_layout->margin_left( ) ) ).
  ENDMETHOD.

ENDCLASS.
