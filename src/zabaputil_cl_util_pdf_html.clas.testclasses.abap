CLASS ltcl_html DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mo_pdf    TYPE REF TO zabaputil_cl_util_pdf.
    DATA mo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    DATA mo_font   TYPE REF TO zabaputil_if_util_pdf_font.

    METHODS setup.
    "! A new document and layout, as every test begins with
    METHODS fresh.

    METHODS text_as_html            FOR TESTING.
    METHODS text_without_tags       FOR TESTING.
    METHODS inline_markup           FOR TESTING.
    METHODS blanks_and_line_breaks  FOR TESTING.
    METHODS entities_of_a_text      FOR TESTING.
    METHODS headings                FOR TESTING.
    METHODS paragraph_alignment     FOR TESTING.
    METHODS colours                 FOR TESTING.
    METHODS lists                   FOR TESTING.
    METHODS list_right_to_left      FOR TESTING.
    METHODS table_of_cells          FOR TESTING.
    METHODS table_right_to_left     FOR TESTING.
    METHODS image_in_the_text       FOR TESTING.
    METHODS skipped_parts           FOR TESTING.
    METHODS broken_html             FOR TESTING.
    METHODS page_break_before       FOR TESTING.
    METHODS structure_of_the_text   FOR TESTING.
    METHODS layout_as_it_was        FOR TESTING.
    METHODS file_of_a_text          FOR TESTING.

    "! Flow HTML into the layout of the test
    METHODS html
      IMPORTING
        val TYPE string.

    "! How often a text is shown on the first page
    METHODS shown
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS content
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_html IMPLEMENTATION.

  METHOD setup.
    fresh( ).
  ENDMETHOD.

  METHOD fresh.
    " A4 in points with a margin of 50, Courier at 10 points: 6 points a
    " character, a line every 12.5 points, the first baseline at 783.28
    mo_pdf = zabaputil_cl_util_pdf=>create( ).
    mo_font = mo_pdf->font( `Courier` ).
    CREATE OBJECT mo_layout EXPORTING PDF = mo_pdf.
    mo_layout->set_margins( left   = 50
                            top    = 50
                            right  = 50
                            bottom = 50 ).
  ENDMETHOD.

  METHOD html.
    zabaputil_cl_util_pdf_html=>flow( pdf    = mo_pdf
                                 layout = mo_layout
                                 val    = val
                                 font   = mo_font ).
  ENDMETHOD.

  METHOD content.
    result = mo_pdf->page( 1 )->content( ).
  ENDMETHOD.

  METHOD shown.
    result = count( val = content( )
                    sub = |{ mo_font->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD text_as_html.
    cl_abap_unit_assert=>assert_equals( exp = `a &amp; b &lt;c&gt;`
                                        act = zabaputil_cl_util_pdf_html=>html_text( `a & b <c>` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_html=>html_text( `` ) ).
  ENDMETHOD.

  METHOD inline_markup.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    " bold is the second font of the document, italic the third; the
    " blank before a word stands before its markup
    html( `<p>a <b>b</b> <em>c</em> <u>d</u></p>` ).
    temp1 = boolc( content( ) CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `a ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( content( ) CS |BT /F2 10 Tf 62 783.28 Td { mo_font->encode( `b` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( content( ) CS |BT /F3 10 Tf 74 783.28 Td { mo_font->encode( `c` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    " the underline is as wide as the letter
    temp4 = boolc( content( ) CS `86 782.28 m 92 782.28 l S` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD blanks_and_line_breaks.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    " blanks, tabs and line feeds are one blank; a br is a line feed, and
    " the markup goes on behind it
    html( |<p>  a\n   b\t c <b>d<br>  e</b></p>| ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `a b c ` ) ).
    temp5 = boolc( content( ) CS |BT /F2 10 Tf 86 783.28 Td { mo_font->encode( `d` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( content( ) CS |BT /F2 10 Tf 50 770.78 Td { mo_font->encode( `e` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp6 ).
  ENDMETHOD.

  METHOD entities_of_a_text.
    " named, decimal and in hex; one that is not known stays, and what
    " looks like a tag afterwards is text
    html( `<p>&amp; &lt;b&gt; &#65;&#x42; &nope; a &lt; b</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `& <b> AB &nope; a < b` ) ).
  ENDMETHOD.

  METHOD headings.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    " a heading is bold and larger by its level; half of the text size is
    " between two paragraphs
    html( `<h1>T</h1><p>x</p><h3>S</h3>` ).
    temp7 = boolc( content( ) CS |BT /F2 20 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( content( ) CS |BT /F2 11.7 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `x` ) ).
  ENDMETHOD.

  METHOD paragraph_alignment.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    " by style or by attribute; 495.28 points between the margins
    html( `<p style="text-align: right">ab</p><p align="center">ab</p><div dir="rtl">ab</div>` ).
    temp9 = boolc( content( ) CS |BT /F1 10 Tf 533.28 783.28 Td| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( content( ) CS |BT /F1 10 Tf 291.64 | ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = content( )
                                                     sub = |BT /F1 10 Tf 533.28 | ) ).
  ENDMETHOD.

  METHOD colours.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    " of a span, a font and a block; #RGB and a name
    html( `<p><span style="color:#C00">a</span><font color="blue">b</font></p><p style="color: #00ff00">c</p>` ).
    temp11 = boolc( content( ) CS |q 0.8 0 0 rg BT /F1 10 Tf 50 783.28 Td <61> Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    temp12 = boolc( content( ) CS |q 0 0 1 rg BT /F1 10 Tf 56 783.28 Td <62> Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    temp13 = boolc( content( ) CS |q 0 1 0 rg BT /F1 10 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp13 ).
  ENDMETHOD.

  METHOD lists.
    DATA temp14 TYPE xsdboolean.
    DATA temp15 TYPE xsdboolean.
    " the items start 18 points further right, their bullet or number
    " stands in that margin; an item that is not closed ends at the next
    html( `<ul><li>one<li>two</ul><ol><li>x</li></ol>` ).
    temp14 = boolc( content( ) CS |BT /F1 10 Tf 68 783.28 Td { mo_font->encode( `one` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    temp15 = boolc( content( ) CS |BT /F1 10 Tf 68 770.78 Td { mo_font->encode( `two` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    " two bullets and the number, each 12.6 points left of its item
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = content( )
                                                     sub = |BT /F1 10 Tf 55.4 | ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `1.` ) ).
    " behind the lists the margin is where it was
    cl_abap_unit_assert=>assert_equals( exp = `50`
                                        act = zabaputil_cl_util_pdf_writer=>num( mo_layout->margin_left( ) ) ).
  ENDMETHOD.

  METHOD table_of_cells.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    " a first row of header cells is the header row; the cells are their
    " text, a column is aligned as its first cell
    html( `<table><tr><th>A</th><th align="right">B</th></tr>` &&
          `<tr><td>1 <b>x</b><br>y</td><td>2</td></tr><tr><td>3</td></tr></table>` ).
    temp16 = boolc( content( ) CS `0.91 0.91 0.91 rg` ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `1 x y` ) ).
    " `2` ends three points before the right margin
    temp17 = boolc( content( ) CS |Tf 536.28 761.78 Td <32> Tj| ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `3` ) ).
  ENDMETHOD.

  METHOD table_right_to_left.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    html( `<table dir="rtl"><tr><td>1</td><td>2</td></tr></table>` ).
    " two columns of 247.64: the first one ends at 545.28, `1` three before it
    temp18 = boolc( content( ) CS |Tf 536.28 780.28 Td <31> Tj| ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    temp19 = boolc( content( ) CS |Tf 288.64 780.28 Td <32> Tj| ).
    cl_abap_unit_assert=>assert_true( temp19 ).
  ENDMETHOD.

  METHOD image_in_the_text.
    " a PNG of 2 x 2 pixels in the HTML itself, 40 pixels wide: 30 points;
    " one that would have to be fetched is left out
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA temp20 TYPE xsdboolean.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    html( |<p>a</p><img src="https://example.org/x.png">| &&
          |<img width="40" src="data:image/png;base64,{ zabaputil_cl_util_pdf_context=>conv_encode_x_base64( lv_png ) }"><p>b</p>| ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = content( )
                                                     sub = ` Do Q` ) ).
    temp20 = boolc( content( ) CS `q 30 0 0 30 50 ` ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `b` ) ).
  ENDMETHOD.

  METHOD skipped_parts.
    " head, style, script and comments are no text - whatever is in them
    html( `<html><head><title>T</title><style>p { color: red } a<b</style></head><body>` &&
          `<script>if (a<b) { x = "</p>"; }</script><!-- <b>no</b> --><p>yes</p></body></html>` ).
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `yes` ) } Tj ET|
                                        act = content( ) ).
  ENDMETHOD.

  METHOD broken_html.
    DATA temp21 TYPE xsdboolean.
    " a tag that is never closed ends with the text, one that was never
    " opened is nothing, an unknown element is its content
    html( `</b>a</div> <x-y>b</x-y> <b>c` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `a b ` ) ).
    temp21 = boolc( content( ) CS |BT /F2 10 Tf 74 783.28 Td { mo_font->encode( `c` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    " nothing at all
    fresh( ).
    html( `` ).
    html( `<p></p><br>` ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD page_break_before.
    DATA temp22 TYPE xsdboolean.
    html( `<p>a</p><h2 style="page-break-before: always">b</h2>` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    temp22 = boolc( mo_pdf->page( 2 )->content( ) CS |BT /F2 15 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp22 ).
  ENDMETHOD.

  METHOD structure_of_the_text.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA temp1 TYPE string_table.
    DATA lt_tag LIKE temp1.
    DATA lv_tag LIKE LINE OF lt_tag.
    " tagged: headings, paragraphs, a list with its items, a table
    mo_pdf->set_pdfua( ).
    html( `<h2>T</h2><p>x</p><ul><li>a</li></ul><table><tr><th>H</th></tr><tr><td>1</td></tr></table>` ).
    lo_struct = mo_pdf->structure( ).
    CLEAR temp1.
    INSERT `Document` INTO TABLE temp1.
    INSERT `H2` INTO TABLE temp1.
    INSERT `P` INTO TABLE temp1.
    INSERT `L` INTO TABLE temp1.
    INSERT `LI` INTO TABLE temp1.
    INSERT `Lbl` INTO TABLE temp1.
    INSERT `LBody` INTO TABLE temp1.
    INSERT `Table` INTO TABLE temp1.
    INSERT `TR` INTO TABLE temp1.
    INSERT `TH` INTO TABLE temp1.
    INSERT `TR` INTO TABLE temp1.
    INSERT `TD` INTO TABLE temp1.
    lt_tag = temp1.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 13 ) ).
    " the list was closed: what follows belongs to the document again
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
  ENDMETHOD.

  METHOD layout_as_it_was.
    DATA temp23 TYPE xsdboolean.
    " behind the HTML the layout has the font and the size of its text
    html( `<h1>T</h1>` ).
    mo_layout->text( `after` ).
    temp23 = boolc( content( ) CS |BT /F1 10 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp23 ).
  ENDMETHOD.

  METHOD file_of_a_text.
    " a file from one call; its title is the one of the HTML
    DATA lv_hex TYPE string.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    lv_hex = zabaputil_cl_util_pdf_html=>render( `<title>My title</title><h1>Hello</h1><p>World</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = substring( val = lv_hex
                                                                           len = 10 ) ).
    temp24 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |/Title <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `My title` ) }>| ) ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    " the one asked for comes first
    lv_hex = zabaputil_cl_util_pdf_html=>render( val   = `<title>My title</title><p>World</p>`
                                            title = `Other` ).
    temp25 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |/Title <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Other` ) }>| ) ).
    cl_abap_unit_assert=>assert_true( temp25 ).
  ENDMETHOD.

  METHOD list_right_to_left.
    DATA temp26 TYPE xsdboolean.
    DATA temp27 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
    " from right to left the items end 18 points before the right margin,
    " and their bullet stands in that margin
    html( `<ul dir="rtl"><li>ab</li></ul><p>cd</p>` ).
    temp26 = boolc( content( ) CS |BT /F1 10 Tf 515.28 783.28 Td { mo_font->encode( `ab` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp26 ).
    temp27 = boolc( content( ) CS |BT /F1 10 Tf 533.88 783.28 Td <95> Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    " behind the list the margins and the direction are what they were
    temp28 = boolc( content( ) CS |BT /F1 10 Tf 50 765.78 Td { mo_font->encode( `cd` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp28 ).
  ENDMETHOD.

  METHOD text_without_tags.
    " the text of every block on a line of its own; what is no text of
    " the document is left out
    cl_abap_unit_assert=>assert_equals(
        exp = |Title\nA bold word & more\none\ntwo\nPos Text\n10 Pump\na < b|
        act = zabaputil_cl_util_pdf_html=>plain_text(
                  `<head><title>no</title><style>p { x: 1 }</style></head><h1>Title</h1>` &&
                  |<p>A  <b>bold</b>\n word &amp; more</p><!-- <p>no</p> --><ul><li>one<li>two</ul>| &&
                  `<table><tr><th>Pos</th><th>Text</th></tr><tr><td>10</td><td>Pump</td></tr></table>a < b` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabaputil_cl_util_pdf_html=>plain_text( `plain` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_html=>plain_text( `<p></p><br>` ) ).
  ENDMETHOD.

ENDCLASS.
