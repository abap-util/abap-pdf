CLASS zabaputil_cl_util_pdf_html DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " Simple HTML as the input of a document: a text that is there as HTML
    " already - a long text, a mail, what an editor of a web page wrote -
    " is flowed into a layout, with its headings, paragraphs, lists and
    " tables.
    "
    "   DATA(lv_file) = zabaputil_cl_util_pdf_html=>render(
    "       `<h1>Hello</h1><p>A <b>bold</b> word.</p><ul><li>one</li><li>two</li></ul>` ).
    "
    " What is read: h1 to h6, p, div, br, hr, b / strong, i / em, u, a (its
    " text, underlined - no link), span and font with a colour, ul / ol /
    " li, table with tr, th and td (the text of its cells), img with a
    " data: address (PNG or JPEG in base64). Of the styles: color,
    " text-align, page-break-before: always; of the attributes: align,
    " dir="rtl", width and height of an image, alt. head, style, script and
    " comments are skipped, an unknown element is its content, and a tag
    " that is never closed ends with the block it is in. It is no browser:
    " no style sheets, no font sizes, no floats, no nested tables.
    "
    " In a tagged document (PDF/UA) the headings, paragraphs, lists,
    " tables and images with an alt text are that in the structure too.

    "! The PDF file of an HTML text
    "! @parameter val         | the HTML
    "! @parameter format      | A3, A4, A5, LETTER or LEGAL
    "! @parameter orientation | P portrait, L landscape
    "! @parameter margin      | the margin on every side, in mm
    "! @parameter size        | the font size of the text in points; the
    "!                          headings are larger by their level
    "! @parameter font        | the bytes of a TrueType or OpenType file for
    "!                          everything; Helvetica without it - Western
    "!                          European characters only
    "! @parameter title       | the title of the document; the title
    "!                          element of the HTML without it
    "! @parameter language    | its language, `en` or `de-DE`
    "! @parameter pdfua       | a tagged PDF that is PDF/UA-1 - needs a font,
    "!                          a title and a language
    CLASS-METHODS render
      IMPORTING
        val           TYPE clike
        format        TYPE clike DEFAULT `A4`
        orientation   TYPE clike DEFAULT `P`
        margin        TYPE numeric DEFAULT 20
        size          TYPE numeric DEFAULT 10
        font          TYPE xstring OPTIONAL
        title         TYPE clike OPTIONAL
        language      TYPE clike OPTIONAL
        pdfua         TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE xstring.

    "! Flow an HTML text into a layout, where its cursor is; the margins
    "! are the layout's, and its font is the one given here afterwards
    "! @parameter pdf    | the document of the layout
    "! @parameter layout | the layout
    "! @parameter val    | the HTML
    "! @parameter font   | the font of the text; its bold and italic cuts
    "!                     are the layout's (set_font_styles), or those of
    "!                     a standard font
    "! @parameter size   | the font size of the text in points
    "! @parameter color  | the colour of the text, RRGGBB
    "! @parameter align  | L, C, R or J, where the HTML says nothing
    "! @parameter rtl    | from right to left where the HTML says nothing:
    "!                     the tables are mirrored, the text ends at the right
    CLASS-METHODS flow
      IMPORTING
        pdf    TYPE REF TO zabaputil_cl_util_pdf
        layout TYPE REF TO zabaputil_cl_util_pdf_layout
        val    TYPE clike
        font   TYPE REF TO zabaputil_if_util_pdf_font
        size   TYPE numeric DEFAULT 10
        color  TYPE clike DEFAULT `000000`
        align  TYPE clike DEFAULT `L`
        rtl    TYPE abap_bool DEFAULT abap_false.

    "! A text as text of HTML: its ampersands and angle brackets as
    "! entities - for a value that is put into HTML and must not be read
    "! as a tag
    CLASS-METHODS html_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! What an HTML text says, without its tags: the text of every block
    "! on a line of its own - for a place that shows text only, a list, a
    "! preview
    CLASS-METHODS plain_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    " an element that is open: what it changed, to put it back when it ends
    TYPES:
      BEGIN OF ty_s_open,
        name    TYPE string,
        "! a block: it ends the line before it and after it
        block   TYPE abap_bool,
        "! how many pieces of markup it opened
        markup  TYPE i,
        align   TYPE string,
        rtl     TYPE abap_bool,
        size    TYPE f,
        tag     TYPE string,
        heading TYPE abap_bool,
        "! a list: the margin it moved
        indent  TYPE f,
        "! an item of a list, open in the structure
        item    TYPE abap_bool,
      END OF ty_s_open.
    TYPES:
      BEGIN OF ty_s_list,
        ordered TYPE abap_bool,
        count   TYPE i,
        "! from right to left: the right margin is the one it moved
        right   TYPE abap_bool,
      END OF ty_s_list.

    DATA mo_pdf     TYPE REF TO zabaputil_cl_util_pdf.
    DATA mo_layout  TYPE REF TO zabaputil_cl_util_pdf_layout.
    DATA mo_font    TYPE REF TO zabaputil_if_util_pdf_font.
    "! points per unit of the document
    DATA mv_scale   TYPE f.
    "! the font size of the text, and of the block that is open
    DATA mv_size    TYPE f.
    DATA mv_block   TYPE f.
    DATA mv_color   TYPE string.
    DATA mv_align   TYPE string.
    DATA mv_rtl     TYPE abap_bool.
    "! what the block is in the structure, and whether it is a heading
    DATA mv_tag     TYPE string.
    DATA mv_heading TYPE abap_bool.
    "! the line so far, as text with the markup of the layout
    DATA mv_inline  TYPE string.
    "! it has text; a blank is due before the next word; a line just began
    DATA mv_text    TYPE abap_bool.
    DATA mv_blank   TYPE abap_bool.
    DATA mv_fresh   TYPE abap_bool.
    "! the line feeds that are written when a text follows them
    DATA mv_breaks  TYPE i.
    "! the markup that is open, innermost last: b, i, u, color=RRGGBB
    DATA mt_markup  TYPE string_table.
    TYPES temp1_80424b2f51 TYPE STANDARD TABLE OF ty_s_open WITH DEFAULT KEY.
DATA mt_open    TYPE temp1_80424b2f51.
    TYPES temp2_80424b2f51 TYPE STANDARD TABLE OF ty_s_list WITH DEFAULT KEY.
DATA mt_list    TYPE temp2_80424b2f51.
    "! the number or bullet of the item that starts with the next line
    DATA mv_label   TYPE string.
    "! the space due before the next block, in points; nothing was drawn yet
    DATA mv_gap     TYPE f.
    DATA mv_drawn   TYPE abap_bool.
    "! inside head, style, script or title: how deep
    DATA mv_skip    TYPE i.
    DATA mv_in_title TYPE abap_bool.
    DATA mv_title   TYPE string.
    "! inside a table: how deep, its rows, the row and the cell that are open
    DATA mv_table       TYPE i.
    DATA mv_table_rtl   TYPE abap_bool.
    DATA mt_row         TYPE zabaputil_cl_util_pdf_layout=>ty_t_text_row.
    DATA mt_title       TYPE string_table.
    DATA mt_cell        TYPE string_table.
    DATA mt_column_align TYPE string_table.
    DATA mv_cell        TYPE string.
    DATA mv_cell_open   TYPE abap_bool.
    DATA mv_row_open    TYPE abap_bool.
    DATA mv_row_head    TYPE abap_bool.

    "! Read the HTML: its tags and the texts between them
    METHODS parse
      IMPORTING
        html TYPE string.

    METHODS open_tag
      IMPORTING
        name  TYPE string
        attrs TYPE string.

    METHODS close_tag
      IMPORTING
        name TYPE string.

    METHODS text_node
      IMPORTING
        val TYPE string.

    "! An element of a table: its rows and cells
    METHODS table_tag
      IMPORTING
        name  TYPE string
        attrs TYPE string
        close TYPE abap_bool.

    "! Write the line so far as a paragraph of the layout
    METHODS flush.

    "! A line feed inside a block
    METHODS line_break.

    "! The space that is due before a block
    METHODS gap.

    "! The innermost element that is open ends
    METHODS pop.

    "! The markup that is open, as opening and as closing tags
    METHODS openers
      RETURNING
        VALUE(result) TYPE string.

    METHODS closers
      RETURNING
        VALUE(result) TYPE string.

    "! What a block says about itself: its alignment, its direction, a
    "! page break before it
    METHODS block_attributes
      IMPORTING
        attrs TYPE string.

    METHODS image
      IMPORTING
        attrs TYPE string.

    METHODS cell_end.

    METHODS row_end.

    METHODS table_end.

    "! The bold cut of the font, for the header row of a table
    METHODS bold_font
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_if_util_pdf_font.

    "! The value of an attribute of a tag; empty when it has none
    CLASS-METHODS attribute
      IMPORTING
        attrs         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a property of a style attribute, in lower case
    CLASS-METHODS style_value
      IMPORTING
        style         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A colour of HTML as RRGGBB; empty for one that is not known
    CLASS-METHODS color_value
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The alignment a tag asks for: L, C, R, J or nothing
    CLASS-METHODS align_value
      IMPORTING
        attrs         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A text with its entities as the characters they stand for
    CLASS-METHODS entities
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A text with every run of blanks, tabs and line feeds as one blank -
    "! also at its start and its end
    CLASS-METHODS collapse
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Whether an element is a block: it starts a line of its own
    CLASS-METHODS is_block
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.



CLASS zabaputil_cl_util_pdf_html IMPLEMENTATION.

  METHOD render.

    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.

    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_layout TYPE REF TO zabaputil_cl_util_pdf_layout.
    DATA lo_html TYPE REF TO zabaputil_cl_util_pdf_html.
    DATA temp3 TYPE string.
    lo_pdf = zabaputil_cl_util_pdf=>create( unit        = `mm`
                                             format      = format
                                             orientation = orientation ).
    IF language IS NOT INITIAL.
      lo_pdf->set_language( language ).
    ENDIF.
    IF pdfua = abap_true.
      lo_pdf->set_pdfua( ).
    ENDIF.
    IF font IS INITIAL.
      lo_font = lo_pdf->font( `Helvetica` ).
    ELSE.
      lo_font = lo_pdf->font_ttf( font ).
    ENDIF.

    CREATE OBJECT lo_layout TYPE zabaputil_cl_util_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->set_margins( left   = margin
                            top    = margin
                            right  = margin
                            bottom = margin ).

    CREATE OBJECT lo_html TYPE zabaputil_cl_util_pdf_html.
    lo_html->mo_pdf = lo_pdf.
    lo_html->mo_layout = lo_layout.
    lo_html->mo_font = lo_font.
    lo_html->mv_scale = lo_pdf->scale( ).
    lo_html->mv_size = size.
    lo_html->mv_block = size.
    lo_html->mv_color = `000000`.
    lo_html->mv_align = `L`.
    lo_html->mv_tag = `P`.
    temp3 = val.
    lo_html->parse( temp3 ).

    " the title of the document: the one asked for, or the one of the HTML
    IF title IS NOT INITIAL.
      lo_pdf->set_info( title = title ).
    ELSEIF lo_html->mv_title IS NOT INITIAL.
      lo_pdf->set_info( title = lo_html->mv_title ).
    ENDIF.

    lo_layout->page( ).
    lo_layout->finish( ).
    result = lo_pdf->render( ).

  ENDMETHOD.

  METHOD flow.

    DATA lo_html TYPE REF TO zabaputil_cl_util_pdf_html.
      DATA temp4 TYPE string.
    DATA temp5 TYPE string.
    CREATE OBJECT lo_html TYPE zabaputil_cl_util_pdf_html.
    lo_html->mo_pdf = pdf.
    lo_html->mo_layout = layout.
    lo_html->mo_font = font.
    lo_html->mv_scale = pdf->scale( ).
    lo_html->mv_size = size.
    IF lo_html->mv_size <= 0.
      lo_html->mv_size = 10.
    ENDIF.
    lo_html->mv_block = lo_html->mv_size.
    lo_html->mv_color = to_upper( color ).
    IF lo_html->mv_color IS INITIAL.
      lo_html->mv_color = `000000`.
    ENDIF.
    lo_html->mv_rtl = rtl.
    lo_html->mv_align = to_upper( align ).
    IF lo_html->mv_align IS INITIAL.
      IF rtl = abap_true.
        temp4 = `R`.
      ELSE.
        temp4 = `L`.
      ENDIF.
      lo_html->mv_align = temp4.
    ENDIF.
    lo_html->mv_tag = `P`.
    temp5 = val.
    lo_html->parse( temp5 ).

    " the layout as it was found: the font and the colour of the text
    layout->set_font( font = font
                      size = lo_html->mv_size ).
    layout->set_color( lo_html->mv_color ).

  ENDMETHOD.

  METHOD html_text.

    result = val.
    result = replace( val  = result
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD plain_text.

    DATA lv_off   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_name  TYPE string.
    DATA lv_rest  TYPE string.
    DATA lv_line  TYPE string.
    DATA lt_line  TYPE string_table.

    DATA temp6 TYPE string.
    DATA lv_html LIKE temp6.
    DATA lv_len TYPE i.
      DATA lv_first TYPE string.
      DATA lv_closing TYPE abap_bool.
      DATA temp1 TYPE xsdboolean.
    temp6 = val.
    lv_html = temp6.
    lv_len = strlen( lv_html ).
    WHILE lv_off < lv_len.
      lv_open = find( val = lv_html
                      sub = `<`
                      off = lv_off ).
      IF lv_open < 0.
        lv_open = lv_len.
      ENDIF.
      IF lv_open > lv_off.
        lv_line = lv_line && collapse( substring( val = lv_html
                                                  off = lv_off
                                                  len = lv_open - lv_off ) ).
      ENDIF.
      IF lv_open >= lv_len.
        EXIT.
      ENDIF.

      IF lv_open + 4 <= lv_len.
        IF substring( val = lv_html
                      off = lv_open
                      len = 4 ) = `<!--`.
          lv_close = find( val = lv_html
                           sub = `-->`
                           off = lv_open ).
          IF lv_close < 0.
            EXIT.
          ENDIF.
          lv_off = lv_close + 3.
          CONTINUE.
        ENDIF.
      ENDIF.
      lv_close = find( val = lv_html
                       sub = `>`
                       off = lv_open ).
      lv_first = ``.
      IF lv_open + 1 < lv_len.
        lv_first = to_lower( substring( val = lv_html
                                        off = lv_open + 1
                                        len = 1 ) ).
      ENDIF.
      " a `<` of the text
      IF lv_close < 0 OR lv_first IS INITIAL OR NOT lv_first CA `abcdefghijklmnopqrstuvwxyz/!?`.
        lv_line = lv_line && `&lt;`.
        lv_off = lv_open + 1.
        CONTINUE.
      ENDIF.

      lv_name = to_lower( substring( val = lv_html
                                     off = lv_open + 1
                                     len = lv_close - lv_open - 1 ) ).
      lv_off = lv_close + 1.
      lv_name = translate( val  = lv_name
                           from = |\r\n\t|
                           to   = `   ` ).
      temp1 = boolc( lv_first = `/` ).
      lv_closing = temp1.
      IF lv_closing = abap_true.
        lv_name = substring( val = lv_name
                             off = 1 ).
      ENDIF.
      CLEAR lv_rest.
      SPLIT condense( lv_name ) AT ` ` INTO lv_name lv_rest.
      lv_name = replace( val  = lv_name
                         sub  = `/`
                         with = ``
                         occ  = 0 ).

      " what is no text of the document
      IF lv_closing = abap_false AND ( lv_name = `script` OR lv_name = `style` OR lv_name = `head` OR lv_name = `title` ).
        lv_close = find( val  = lv_html
                         sub  = |</{ lv_name }|
                         off  = lv_off
                         case = abap_false ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_off = lv_close.
        CONTINUE.
      ENDIF.

      " a block, a row or a line feed ends the line; a cell is a word
      IF lv_name = `br` OR lv_name = `hr` OR lv_name = `tr` OR lv_name = `table` OR is_block( lv_name ) = abap_true.
        lv_line = entities( condense( lv_line ) ).
        IF lv_line IS NOT INITIAL.
          INSERT lv_line INTO TABLE lt_line.
        ENDIF.
        CLEAR lv_line.
      ELSEIF lv_name = `td` OR lv_name = `th`.
        lv_line = lv_line && ` `.
      ENDIF.
    ENDWHILE.

    lv_line = entities( condense( lv_line ) ).
    IF lv_line IS NOT INITIAL.
      INSERT lv_line INTO TABLE lt_line.
    ENDIF.
    result = concat_lines_of( table = lt_line
                              sep   = |\n| ).

  ENDMETHOD.

  METHOD parse.

    DATA lv_off   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_tag   TYPE string.
    DATA lv_name  TYPE string.
    DATA lv_attrs TYPE string.

    DATA lv_len TYPE i.
      DATA lv_first TYPE string.
    lv_len = strlen( html ).
    mv_inline = openers( ).
    mv_fresh = abap_true.

    WHILE lv_off < lv_len.
      lv_open = find( val = html
                      sub = `<`
                      off = lv_off ).
      IF lv_open < 0.
        text_node( substring( val = html
                              off = lv_off ) ).
        EXIT.
      ENDIF.
      IF lv_open > lv_off.
        text_node( substring( val = html
                              off = lv_off
                              len = lv_open - lv_off ) ).
      ENDIF.

      " a comment, whatever is in it
      IF lv_open + 4 <= lv_len.
        IF substring( val = html
                      off = lv_open
                      len = 4 ) = `<!--`.
          lv_close = find( val = html
                           sub = `-->`
                           off = lv_open ).
          IF lv_close < 0.
            EXIT.
          ENDIF.
          lv_off = lv_close + 3.
          CONTINUE.
        ENDIF.
      ENDIF.

      lv_close = find( val = html
                       sub = `>`
                       off = lv_open ).
      " a tag starts with a letter or a slash, a declaration with ! or ?:
      " any other `<` is one of the text
      lv_first = ``.
      IF lv_open + 1 < lv_len.
        lv_first = to_lower( substring( val = html
                                        off = lv_open + 1
                                        len = 1 ) ).
      ENDIF.
      IF lv_close < 0 OR lv_first IS INITIAL OR NOT lv_first CA `abcdefghijklmnopqrstuvwxyz/!?`.
        text_node( `&lt;` ).
        lv_off = lv_open + 1.
        CONTINUE.
      ENDIF.

      lv_tag = substring( val = html
                          off = lv_open + 1
                          len = lv_close - lv_open - 1 ).
      lv_off = lv_close + 1.
      IF lv_first = `!` OR lv_first = `?`.
        CONTINUE.
      ENDIF.

      " the name, and the attributes on one line
      lv_tag = replace( val  = lv_tag
                        sub  = |\r|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\n|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\t|
                        with = ` `
                        occ  = 0 ).
      IF lv_first = `/`.
        close_tag( to_lower( condense( substring( val = lv_tag
                                                  off = 1 ) ) ) ).
        CONTINUE.
      ENDIF.
      CLEAR lv_name.
      CLEAR lv_attrs.
      SPLIT lv_tag AT ` ` INTO lv_name lv_attrs.
      lv_name = to_lower( lv_name ).
      " <br/>
      IF strlen( lv_name ) > 1 AND substring( val = lv_name
                                              off = strlen( lv_name ) - 1 ) = `/`.
        lv_name = substring( val = lv_name
                             len = strlen( lv_name ) - 1 ).
      ENDIF.
      open_tag( name  = lv_name
                attrs = lv_attrs ).

      " a script or a style sheet is no HTML: on to where it ends
      IF lv_name = `script` OR lv_name = `style`.
        lv_close = find( val  = html
                         sub  = |</{ lv_name }|
                         off  = lv_off
                         case = abap_false ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_off = lv_close.
      ENDIF.
    ENDWHILE.

    " what was never closed ends here
    IF mv_table > 0.
      mv_table = 0.
      table_end( ).
    ENDIF.
    WHILE mt_open IS NOT INITIAL.
      pop( ).
    ENDWHILE.
    flush( ).

  ENDMETHOD.

  METHOD is_block.

    " a name between two blanks; none has a blank in it
    DATA lv_blocks TYPE string.
    DATA temp2 TYPE xsdboolean.
    lv_blocks = ` p div h1 h2 h3 h4 h5 h6 li ul ol blockquote center section article header footer main ` &&
                      `address pre dl dt dd body html `.
    IF name IS INITIAL OR name CA ` `.
      RETURN.
    ENDIF.
    temp2 = boolc( find( val = lv_blocks sub = | { name } | ) >= 0 ).
    result = temp2.

  ENDMETHOD.

  METHOD open_tag.

    DATA ls_open TYPE ty_s_open.
        DATA temp3 TYPE xsdboolean.
      DATA temp4 TYPE xsdboolean.
      FIELD-SYMBOLS <temp7> LIKE LINE OF mt_open.
      DATA temp8 LIKE sy-tabix.
    DATA lv_step TYPE f.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
        DATA temp9 TYPE i.
        DATA lv_percent LIKE temp9.
        DATA temp10 TYPE zabaputil_cl_util_pdf_html=>ty_s_list.
        DATA temp5 TYPE xsdboolean.
          FIELD-SYMBOLS <list> TYPE zabaputil_cl_util_pdf_html=>ty_s_list.
          DATA temp11 TYPE string.
    DATA lv_color TYPE string.
      DATA temp12 LIKE LINE OF mt_markup.
        DATA lv_from TYPE i.
        DATA lv_markup LIKE LINE OF mt_markup.

    " inside head, style, script or title nothing is read
    IF mv_skip > 0.
      IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
        mv_skip = mv_skip + 1.
        temp3 = boolc( name = `title` ).
        mv_in_title = temp3.
      ENDIF.
      RETURN.
    ENDIF.
    IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
      mv_skip = 1.
      temp4 = boolc( name = `title` ).
      mv_in_title = temp4.
      RETURN.
    ENDIF.

    IF mv_table > 0 OR name = `table`.
      table_tag( name  = name
                 attrs = attrs
                 close = abap_false ).
      RETURN.
    ENDIF.

    " the elements without content
    CASE name.
      WHEN `br`.
        line_break( ).
        RETURN.
      WHEN `hr`.
        flush( ).
        gap( ).
        mo_layout->rule( ).
        mv_drawn = abap_true.
        RETURN.
      WHEN `img`.
        image( attrs ).
        RETURN.
      WHEN `meta` OR `link` OR `input` OR `col` OR `wbr` OR `base` OR `source`.
        RETURN.
    ENDCASE.

    " a paragraph that was not closed ends where the next one starts,
    " and so does an item of a list
    IF ( name = `p` OR name = `li` ) AND mt_open IS NOT INITIAL.
      temp8 = sy-tabix.
      READ TABLE mt_open INDEX lines( mt_open ) ASSIGNING <temp7>.
      sy-tabix = temp8.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp7>-name = name.
        pop( ).
      ENDIF.
    ENDIF.

    ls_open-name = name.
    ls_open-block = is_block( name ).
    ls_open-align = mv_align.
    ls_open-rtl = mv_rtl.
    ls_open-size = mv_block.
    ls_open-tag = mv_tag.
    ls_open-heading = mv_heading.

    lv_step = mv_size * 18 / 10 / mv_scale.
    lo_struct = mo_pdf->structure( ).

    IF ls_open-block = abap_true.
      flush( ).
      block_attributes( attrs ).
    ENDIF.

    CASE name.
      WHEN `b` OR `strong`.
        INSERT `b` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `i` OR `em` OR `cite`.
        INSERT `i` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `u` OR `ins`.
        INSERT `u` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `a`.
        " what a link looks like - it leads nowhere
        INSERT `u` INTO TABLE mt_markup.
        INSERT `color=0000CC` INTO TABLE mt_markup.
        ls_open-markup = 2.
      WHEN `h1` OR `h2` OR `h3` OR `h4` OR `h5` OR `h6`.
        " as a browser sizes them: 2, 1.5, 1.17, 1, 0.83 and 0.67 of the text
        " in a variable of its own: the 7.02 downport loses what stands
        " behind a SWITCH in a calculation
        CASE name.
          WHEN `h1`.
            temp9 = 200.
          WHEN `h2`.
            temp9 = 150.
          WHEN `h3`.
            temp9 = 117.
          WHEN `h4`.
            temp9 = 100.
          WHEN `h5`.
            temp9 = 83.
          WHEN OTHERS.
            temp9 = 67.
        ENDCASE.
        lv_percent = temp9.
        mv_block = mv_size * lv_percent / 100.
        mv_tag = to_upper( name ).
        mv_heading = abap_true.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_block * 6 / 10 ).
      WHEN `p` OR `blockquote` OR `pre`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `ul` OR `ol`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
        mo_layout->indent( val   = lv_step
                           right = mv_rtl ).
        ls_open-indent = lv_step.
        CLEAR temp10.
        temp5 = boolc( name = `ol` ).
        temp10-ordered = temp5.
        temp10-right = mv_rtl.
        INSERT temp10 INTO TABLE mt_list.
        lo_struct->open( tag = `L` ).
      WHEN `li`.
        " its number or its bullet, written with its first line
        IF mt_list IS NOT INITIAL.
          READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <list>.
          <list>-count = <list>-count + 1.
          IF <list>-ordered = abap_true.
            temp11 = |{ <list>-count }.|.
          ELSE.
            temp11 = zabaputil_cl_util_pdf_font_std=>char( 8226 ).
          ENDIF.
          mv_label = temp11.
          lo_struct->open( tag = `LI` ).
          ls_open-item = abap_true.
        ENDIF.
    ENDCASE.

    " a colour of its own
    lv_color = color_value( style_value( style = attribute( attrs = attrs
                                                                  name  = `style` )
                                               name  = `color` ) ).
    IF lv_color IS INITIAL AND name = `font`.
      lv_color = color_value( attribute( attrs = attrs
                                         name  = `color` ) ).
    ENDIF.
    IF lv_color IS NOT INITIAL.
      temp12 = |color={ lv_color }|.
      INSERT temp12 INTO TABLE mt_markup.
      ls_open-markup = ls_open-markup + 1.
    ENDIF.

    " the markup this element opened, in the line that is open
    IF ls_open-markup > 0.
      IF ls_open-block = abap_true.
        mv_inline = openers( ).
      ELSE.
        " the blank that is due stands before the markup, not in it: an
        " underline starts with the word
        IF mv_blank = abap_true AND mv_fresh = abap_false.
          mv_inline = mv_inline && ` `.
          mv_blank = abap_false.
        ENDIF.
        lv_from = lines( mt_markup ) - ls_open-markup + 1.
        LOOP AT mt_markup INTO lv_markup FROM lv_from.
          mv_inline = |{ mv_inline }<{ lv_markup }>|.
        ENDLOOP.
      ENDIF.
    ENDIF.

    INSERT ls_open INTO TABLE mt_open.

  ENDMETHOD.

  METHOD close_tag.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp13> LIKE LINE OF mt_open.
      DATA temp14 LIKE sy-tabix.

    IF mv_skip > 0.
      IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
        mv_skip = mv_skip - 1.
        mv_in_title = abap_false.
      ENDIF.
      RETURN.
    ENDIF.

    IF mv_table > 0.
      table_tag( name  = name
                 attrs = ``
                 close = abap_true ).
      RETURN.
    ENDIF.

    " the element this closes, and everything that was opened in it; a
    " closing tag without an opening one is nothing
    lv_index = lines( mt_open ).
    WHILE lv_index >= 1.
      temp14 = sy-tabix.
      READ TABLE mt_open INDEX lv_index ASSIGNING <temp13>.
      sy-tabix = temp14.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp13>-name = name.
        EXIT.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.
    IF lv_index < 1.
      " a paragraph that was closed without being opened is an empty line
      IF name = `p`.
        flush( ).
      ENDIF.
      RETURN.
    ENDIF.
    WHILE lines( mt_open ) >= lv_index.
      pop( ).
    ENDWHILE.

  ENDMETHOD.

  METHOD pop.

    DATA lv_last TYPE i.
    DATA ls_open LIKE LINE OF mt_open.
    FIELD-SYMBOLS <temp1> LIKE LINE OF mt_open.
    DATA temp2 LIKE sy-tabix.
      DATA lv_count LIKE ls_open-markup.
      DATA lv_at TYPE i.
        DATA lv_markup LIKE LINE OF mt_markup.
        FIELD-SYMBOLS <temp3> LIKE LINE OF mt_markup.
        DATA temp4 LIKE sy-tabix.
        DATA temp15 TYPE string.
          FIELD-SYMBOLS <temp16> LIKE LINE OF mt_list.
          DATA temp17 LIKE sy-tabix.
    lv_last = lines( mt_open ).
    IF lv_last = 0.
      RETURN.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE mt_open INDEX lv_last ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_open = <temp1>.
    DELETE mt_open INDEX lv_last.

    IF ls_open-block = abap_true.
      flush( ).
    ELSE.
      " the markup of an element in the line ends in the line
      lv_count = ls_open-markup.
      lv_at = lines( mt_markup ).
      WHILE lv_count > 0 AND lv_at >= 1.
        temp4 = sy-tabix.
        READ TABLE mt_markup INDEX lv_at ASSIGNING <temp3>.
        sy-tabix = temp4.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_markup = <temp3>.
        IF strlen( lv_markup ) > 5 AND lv_markup CP `color=*`.
          temp15 = |{ mv_inline }</color>|.
        ELSE.
          temp15 = |{ mv_inline }</{ lv_markup }>|.
        ENDIF.
        mv_inline = temp15.
        lv_at = lv_at - 1.
        lv_count = lv_count - 1.
      ENDWHILE.
    ENDIF.
    DO ls_open-markup TIMES.
      IF mt_markup IS NOT INITIAL.
        DELETE mt_markup INDEX lines( mt_markup ).
      ENDIF.
    ENDDO.
    IF ls_open-block = abap_true.
      mv_inline = openers( ).
    ENDIF.

    " a heading leaves less room below it than above it
    IF mv_heading = abap_true AND ls_open-heading = abap_false.
      mv_gap = nmax( val1 = mv_gap
                     val2 = mv_block * 3 / 10 ).
    ENDIF.
    mv_align = ls_open-align.
    mv_rtl = ls_open-rtl.
    mv_block = ls_open-size.
    mv_tag = ls_open-tag.
    mv_heading = ls_open-heading.

    CASE ls_open-name.
      WHEN `p` OR `blockquote` OR `pre`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `ul` OR `ol`.
        IF mt_list IS NOT INITIAL.
          temp17 = sy-tabix.
          READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp16>.
          sy-tabix = temp17.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          mo_layout->indent( val   = 0 - ls_open-indent
                             right = <temp16>-right ).
          DELETE mt_list INDEX lines( mt_list ).
        ENDIF.
        mo_pdf->structure( )->close( ).
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `li`.
        CLEAR mv_label.
        IF ls_open-item = abap_true.
          mo_pdf->structure( )->close( ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD openers.

    DATA lv_markup LIKE LINE OF mt_markup.
    LOOP AT mt_markup INTO lv_markup.
      result = |{ result }<{ lv_markup }>|.
    ENDLOOP.

  ENDMETHOD.

  METHOD closers.

    DATA lv_index TYPE i.
      DATA lv_markup LIKE LINE OF mt_markup.
      FIELD-SYMBOLS <temp5> LIKE LINE OF mt_markup.
      DATA temp6 LIKE sy-tabix.
    lv_index = lines( mt_markup ).
    WHILE lv_index >= 1.
      temp6 = sy-tabix.
      READ TABLE mt_markup INDEX lv_index ASSIGNING <temp5>.
      sy-tabix = temp6.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_markup = <temp5>.
      IF strlen( lv_markup ) > 5 AND lv_markup CP `color=*`.
        result = |{ result }</color>|.
      ELSE.
        result = |{ result }</{ lv_markup }>|.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD block_attributes.

    DATA lv_style TYPE string.
    DATA lv_align TYPE string.
    DATA lv_break TYPE string.
    lv_style = attribute( attrs = attrs
                                name  = `style` ).
    IF to_lower( attribute( attrs = attrs
                            name  = `dir` ) ) = `rtl`.
      mv_rtl = abap_true.
      mv_align = `R`.
    ENDIF.
    lv_align = align_value( attrs ).
    IF lv_align IS NOT INITIAL.
      mv_align = lv_align.
    ENDIF.
    lv_break = style_value( style = lv_style
                                  name  = `page-break-before` ).
    IF lv_break IS INITIAL.
      lv_break = style_value( style = lv_style
                              name  = `break-before` ).
    ENDIF.
    IF ( lv_break = `always` OR lv_break = `page` ) AND mv_drawn = abap_true.
      mo_layout->page_break( ).
      mv_gap = 0.
      mv_drawn = abap_false.
    ENDIF.

  ENDMETHOD.

  METHOD text_node.
    DATA lv_text TYPE string.
    DATA lv_lead TYPE abap_bool.
    DATA temp6 TYPE xsdboolean.
    DATA lv_trail TYPE abap_bool.
    DATA temp7 TYPE xsdboolean.
        DATA temp8 TYPE xsdboolean.

    IF mv_skip > 0.
      IF mv_in_title = abap_true.
        mv_title = condense( mv_title && entities( collapse( val ) ) ).
      ENDIF.
      RETURN.
    ENDIF.

    lv_text = collapse( val ).
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    temp6 = boolc( substring( val = lv_text len = 1 ) = ` ` ).
    lv_lead = temp6.
    temp7 = boolc( substring( val = lv_text off = strlen( lv_text ) - 1 ) = ` ` ).
    lv_trail = temp7.
    lv_text = entities( condense( lv_text ) ).

    " the text of a cell of a table: plain, the layout wraps it
    IF mv_table > 0.
      IF mv_cell_open = abap_false.
        RETURN.
      ENDIF.
      IF lv_text IS INITIAL.
        temp8 = boolc( mv_cell IS NOT INITIAL ).
        mv_blank = temp8.
        RETURN.
      ENDIF.
      IF mv_cell IS NOT INITIAL AND ( lv_lead = abap_true OR mv_blank = abap_true ).
        mv_cell = mv_cell && ` `.
      ENDIF.
      mv_cell = mv_cell && lv_text.
      mv_blank = lv_trail.
      RETURN.
    ENDIF.

    " blanks alone: one blank between two words, none at the start of a line
    IF lv_text IS INITIAL.
      IF mv_text = abap_true AND mv_fresh = abap_false.
        mv_blank = abap_true.
      ENDIF.
      RETURN.
    ENDIF.
    " the line feeds that are due: the markup ends with the line and
    " starts again in the next one - the layout reads every line by itself
    IF mv_breaks > 0.
      mv_inline = |{ mv_inline }{ closers( ) }{ repeat( val = |\n|
                                                        occ = mv_breaks ) }{ openers( ) }|.
      mv_breaks = 0.
      mv_fresh = abap_true.
    ENDIF.
    IF mv_fresh = abap_false AND ( lv_lead = abap_true OR mv_blank = abap_true ).
      mv_inline = mv_inline && ` `.
    ENDIF.
    " a `<` of the text is none of the markup of the layout
    mv_inline = mv_inline && replace( val  = lv_text
                                      sub  = `<`
                                      with = `<lt>`
                                      occ  = 0 ).
    mv_text = abap_true.
    mv_fresh = abap_false.
    mv_blank = lv_trail.

  ENDMETHOD.

  METHOD line_break.

    " it is written when a text follows it: a line feed at the end of a
    " block is none, as in a browser
    mv_breaks = mv_breaks + 1.
    mv_blank = abap_false.

  ENDMETHOD.

  METHOD gap.

    " add_space( 0 ) would be a whole line
    IF mv_drawn = abap_true AND mv_gap > 0.
      mo_layout->add_space( mv_gap / mv_scale ).
    ENDIF.
    mv_gap = 0.

  ENDMETHOD.

  METHOD flush.
    DATA lv_text TYPE string.
    DATA lv_tag LIKE mv_tag.
      DATA lv_step TYPE f.
      DATA lv_right LIKE abap_false.
        FIELD-SYMBOLS <temp18> LIKE LINE OF mt_list.
        DATA temp19 LIKE sy-tabix.
      DATA lv_y TYPE f.
      DATA temp20 TYPE string.

    mv_breaks = 0.
    IF mv_text = abap_false.
      mv_inline = openers( ).
      mv_fresh = abap_true.
      mv_blank = abap_false.
      RETURN.
    ENDIF.

    lv_text = mv_inline && closers( ).
    IF mv_heading = abap_true.
      lv_text = |<b>{ lv_text }</b>|.
    ENDIF.
    gap( ).
    mo_layout->set_font( font = mo_font
                         size = mv_block ).
    mo_layout->set_color( mv_color ).

    lv_tag = mv_tag.
    IF mv_label IS NOT INITIAL.
      " the number or the bullet stands in the margin the list moved, on
      " the line the item starts with
      lv_step = mv_size * 18 / 10 / mv_scale.
      lv_right = abap_false.
      IF mt_list IS NOT INITIAL.
        temp19 = sy-tabix.
        READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp18>.
        sy-tabix = temp19.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_right = <temp18>-right.
      ENDIF.
      mo_layout->ensure_space( mv_block * 3 / 2 / mv_scale ).
      lv_y = mo_layout->y( ).
      mo_layout->indent( val   = 0 - lv_step * 7 / 10
                         right = lv_right ).
      IF lv_right = abap_true.
        temp20 = `R`.
      ELSE.
        temp20 = `L`.
      ENDIF.
      mo_layout->text( val   = mv_label
                       align = temp20
                       tag   = `Lbl` ).
      mo_layout->indent( val   = lv_step * 7 / 10
                         right = lv_right ).
      mo_layout->set_y( lv_y ).
      CLEAR mv_label.
      lv_tag = `LBody`.
    ENDIF.

    mo_layout->rich_text( val   = lv_text
                          align = mv_align
                          tag   = lv_tag ).
    mv_drawn = abap_true.
    mv_text = abap_false.
    mv_fresh = abap_true.
    mv_blank = abap_false.
    mv_inline = openers( ).

  ENDMETHOD.

  METHOD image.

    DATA lv_w TYPE f.
    DATA lv_h TYPE f.

    " an image that is in the HTML itself; nothing is fetched from anywhere
    DATA lv_src TYPE string.
    DATA lv_at TYPE i.
    DATA lo_image TYPE REF TO zabaputil_cl_util_pdf_image.
    DATA lv_width TYPE string.
    DATA lv_height TYPE string.
    DATA lv_y TYPE f.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_alt TYPE string.
    lv_src = attribute( attrs = attrs
                              name  = `src` ).
    lv_at = find( val = lv_src
                        sub = `base64,` ).
    IF strlen( lv_src ) < 11 OR lv_at < 0.
      RETURN.
    ENDIF.
    IF to_lower( substring( val = lv_src
                            len = 11 ) ) <> `data:image/`.
      RETURN.
    ENDIF.
    lo_image = mo_pdf->image( zabaputil_cl_util_pdf_context=>conv_decode_x_base64(
                                        substring( val = lv_src
                                                   off = lv_at + 7 ) ) ).

    " its size in pixels of the screen, 96 an inch; its own without
    lv_width = attribute( attrs = attrs
                                name  = `width` ).
    lv_height = attribute( attrs = attrs
                                 name  = `height` ).
    IF lv_width IS NOT INITIAL AND lv_width CO `0123456789`.
      lv_w = lv_width.
      lv_w = lv_w * 3 / 4 / mv_scale.
    ENDIF.
    IF lv_height IS NOT INITIAL AND lv_height CO `0123456789`.
      lv_h = lv_height.
      lv_h = lv_h * 3 / 4 / mv_scale.
    ENDIF.
    IF lv_w <= 0 AND lv_h <= 0.
      lv_w = lo_image->width( ) / mv_scale.
      lv_h = lo_image->height( ) / mv_scale.
    ELSEIF lv_h <= 0.
      lv_h = lv_w * lo_image->height( ) / lo_image->width( ).
    ELSEIF lv_w <= 0.
      lv_w = lv_h * lo_image->width( ) / lo_image->height( ).
    ENDIF.

    flush( ).
    gap( ).
    mo_layout->ensure_space( lv_h ).
    lv_y = mo_layout->y( ).
    lo_page = mo_layout->page( ).
    " a figure of the structure when the HTML says what it shows
    lv_alt = entities( attribute( attrs = attrs
                                        name  = `alt` ) ).
    IF lv_alt IS NOT INITIAL.
      lo_page->tag_begin( tag = `Figure`
                          alt = lv_alt ).
    ENDIF.
    lo_page->image( image = lo_image
                    x     = mo_layout->margin_left( )
                    y     = lv_y
                    w     = lv_w
                    h     = lv_h ).
    IF lv_alt IS NOT INITIAL.
      lo_page->tag_end( ).
    ENDIF.
    mo_layout->set_y( lv_y + lv_h ).
    mv_drawn = abap_true.
    mv_gap = mv_size / 2.

  ENDMETHOD.

  METHOD table_tag.
        DATA temp9 TYPE xsdboolean.

    IF name = `table`.
      IF close = abap_true.
        mv_table = mv_table - 1.
        IF mv_table = 0.
          table_end( ).
        ENDIF.
      ELSEIF mv_table = 0.
        " a table starts: the line before it ends
        flush( ).
        mv_table = 1.
        CLEAR mt_row.
        CLEAR mt_title.
        CLEAR mt_cell.
        CLEAR mt_column_align.
        CLEAR mv_cell.
        mv_cell_open = abap_false.
        mv_row_open = abap_false.
        mv_blank = abap_false.
        temp9 = boolc( mv_rtl = abap_true OR to_lower( attribute( attrs = attrs name = `dir` ) ) = `rtl` ).
        mv_table_rtl = temp9.
      ELSE.
        " a table in a cell is text of the cell
        mv_table = mv_table + 1.
      ENDIF.
      RETURN.
    ENDIF.

    " what is in a table inside a cell, and what is no row and no cell:
    " a blank between two words
    IF mv_table > 1 OR ( name <> `tr` AND name <> `td` AND name <> `th` ).
      IF mv_cell_open = abap_true AND mv_cell IS NOT INITIAL
          AND ( name = `br` OR name = `p` OR name = `div` OR name = `li` OR name = `tr` OR name = `td` OR name = `th` ).
        mv_blank = abap_true.
      ENDIF.
      RETURN.
    ENDIF.

    IF name = `tr`.
      row_end( ).
      IF close = abap_false.
        mv_row_open = abap_true.
        mv_row_head = abap_true.
      ENDIF.
      RETURN.
    ENDIF.

    cell_end( ).
    IF close = abap_true.
      RETURN.
    ENDIF.
    " a cell without a row is the first of one
    IF mv_row_open = abap_false.
      mv_row_open = abap_true.
      mv_row_head = abap_true.
    ENDIF.
    mv_cell_open = abap_true.
    mv_blank = abap_false.
    CLEAR mv_cell.
    IF name = `td`.
      mv_row_head = abap_false.
    ENDIF.
    " a column is aligned as its first cell says
    IF lines( mt_column_align ) <= lines( mt_cell ).
      INSERT align_value( attrs ) INTO TABLE mt_column_align.
    ENDIF.

  ENDMETHOD.

  METHOD cell_end.

    IF mv_cell_open = abap_true.
      INSERT mv_cell INTO TABLE mt_cell.
    ENDIF.
    mv_cell_open = abap_false.
    mv_blank = abap_false.
    CLEAR mv_cell.

  ENDMETHOD.

  METHOD row_end.

    cell_end( ).
    IF mv_row_open = abap_true AND mt_cell IS NOT INITIAL.
      " a first row of header cells only is the header row of the table
      IF mv_row_head = abap_true AND mt_title IS INITIAL AND mt_row IS INITIAL.
        mt_title = mt_cell.
      ELSE.
        INSERT mt_cell INTO TABLE mt_row.
      ENDIF.
    ENDIF.
    mv_row_open = abap_false.
    CLEAR mt_cell.

  ENDMETHOD.

  METHOD table_end.

    DATA lt_column TYPE zabaputil_cl_util_pdf_layout=>ty_t_column.
    DATA ls_column TYPE zabaputil_cl_util_pdf_layout=>ty_s_column.
    DATA lv_count TYPE i.
    FIELD-SYMBOLS <row> LIKE LINE OF mt_row.
        FIELD-SYMBOLS <temp21> LIKE LINE OF mt_title.
        DATA temp22 LIKE sy-tabix.
        FIELD-SYMBOLS <temp23> LIKE LINE OF mt_column_align.
        DATA temp24 LIKE sy-tabix.
    DATA temp25 TYPE zabaputil_cl_util_pdf_layout=>ty_s_table_options.

    row_end( ).
    lv_count = lines( mt_title ).
    LOOP AT mt_row ASSIGNING <row>.
      lv_count = nmax( val1 = lv_count
                       val2 = lines( <row> ) ).
    ENDLOOP.
    IF lv_count = 0.
      RETURN.
    ENDIF.

    " the columns share the width; the titles are those of the header row
    DO lv_count TIMES.
      CLEAR ls_column.
      ls_column-name = |C{ sy-index }|.
      IF sy-index <= lines( mt_title ).
        temp22 = sy-tabix.
        READ TABLE mt_title INDEX sy-index ASSIGNING <temp21>.
        sy-tabix = temp22.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_column-title = <temp21>.
      ENDIF.
      IF sy-index <= lines( mt_column_align ).
        temp24 = sy-tabix.
        READ TABLE mt_column_align INDEX sy-index ASSIGNING <temp23>.
        sy-tabix = temp24.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_column-align = <temp23>.
      ENDIF.
      " justified is nothing a cell knows
      IF ls_column-align = `J`.
        ls_column-align = `L`.
      ENDIF.
      INSERT ls_column INTO TABLE lt_column.
    ENDDO.

    gap( ).
    mo_layout->set_font( font = mo_font
                         size = mv_size ).
    mo_layout->set_color( mv_color ).
    CLEAR temp25.
    temp25-rtl = mv_table_rtl.
    mo_layout->table_text( columns     = lt_column
                           rows        = mt_row
                           header_font = bold_font( )
                           options     = temp25 ).
    mv_drawn = abap_true.
    mv_gap = mv_size / 2.
    mv_inline = openers( ).
    mv_text = abap_false.
    mv_fresh = abap_true.
    mv_blank = abap_false.
    CLEAR mt_row.
    CLEAR mt_title.
    CLEAR mt_column_align.

  ENDMETHOD.

  METHOD bold_font.

    DATA lo_std TYPE REF TO zabaputil_cl_util_pdf_font_std.

    " a standard font has a bold cut; an embedded one is what it is
    result = mo_font.
    TRY.
        lo_std ?= mo_font.
        result = mo_pdf->font( zabaputil_cl_util_pdf_font_std=>styled( name   = lo_std->name( )
                                                                  bold   = abap_true
                                                                  italic = abap_false ) ).
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD attribute.

    DATA lv_off  TYPE i.
    DATA lv_at   TYPE i.
    DATA lv_end  TYPE i.
    DATA lv_rest TYPE string.

    DATA lv_low TYPE string.
    DATA lv_len TYPE i.
      DATA lv_quote TYPE string.
    lv_low = to_lower( attrs ).
    lv_len = strlen( lv_low ).
    WHILE lv_off < lv_len.
      lv_at = find( val = lv_low
                    sub = name
                    off = lv_off ).
      IF lv_at < 0.
        RETURN.
      ENDIF.
      lv_end = lv_at + strlen( name ).
      lv_off = lv_end.
      " a name of its own: a blank or nothing before it, a = behind it
      IF lv_at > 0.
        IF substring( val = lv_low
                      off = lv_at - 1
                      len = 1 ) <> ` `.
          CONTINUE.
        ENDIF.
      ENDIF.
      lv_rest = shift_left( val = substring( val = attrs
                                             off = lv_end )
                            sub = ` ` ).
      IF lv_rest IS INITIAL.
        RETURN.
      ENDIF.
      IF substring( val = lv_rest
                    len = 1 ) <> `=`.
        CONTINUE.
      ENDIF.
      lv_rest = shift_left( val = substring( val = lv_rest
                                             off = 1 )
                            sub = ` ` ).
      IF lv_rest IS INITIAL.
        RETURN.
      ENDIF.
      " in quotes of either kind, or up to the next blank
      lv_quote = substring( val = lv_rest
                                  len = 1 ).
      IF lv_quote = `"` OR lv_quote = `'`.
        lv_rest = substring( val = lv_rest
                             off = 1 ).
        lv_at = find( val = lv_rest
                      sub = lv_quote ).
      ELSE.
        lv_at = find( val = lv_rest
                      sub = ` ` ).
      ENDIF.
      IF lv_at < 0.
        result = lv_rest.
      ELSE.
        result = substring( val = lv_rest
                            len = lv_at ).
      ENDIF.
      " a slash that closes the tag is no part of the value
      IF lv_quote <> `"` AND lv_quote <> `'` AND strlen( result ) > 1.
        IF substring( val = result
                      off = strlen( result ) - 1 ) = `/`.
          result = substring( val = result
                              len = strlen( result ) - 1 ).
        ENDIF.
      ENDIF.
      RETURN.
    ENDWHILE.

  ENDMETHOD.

  METHOD style_value.

    DATA lv_key   TYPE string.
    DATA lv_value TYPE string.

    TYPES temp3 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp3.
    DATA lv_part LIKE LINE OF lt_part.
    SPLIT style AT `;` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      CLEAR lv_key.
      CLEAR lv_value.
      SPLIT lv_part AT `:` INTO lv_key lv_value.
      IF to_lower( condense( lv_key ) ) = name.
        result = to_lower( condense( lv_value ) ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD color_value.

    DATA lv_value TYPE string.
    DATA temp26 TYPE string.
    lv_value = to_upper( condense( val ) ).
    IF lv_value IS INITIAL.
      RETURN.
    ENDIF.
    IF substring( val = lv_value
                  len = 1 ) = `#`.
      lv_value = substring( val = lv_value
                            off = 1 ).
      " #RGB is #RRGGBB
      IF strlen( lv_value ) = 3.
        lv_value = |{ lv_value(1) }{ lv_value(1) }{ lv_value+1(1) }{ lv_value+1(1) }{ lv_value+2(1) }{ lv_value+2(1) }|.
      ENDIF.
      IF strlen( lv_value ) = 6 AND lv_value CO `0123456789ABCDEF`.
        result = lv_value.
      ENDIF.
      RETURN.
    ENDIF.
    CASE lv_value.
      WHEN `BLACK`.
        temp26 = `000000`.
      WHEN `WHITE`.
        temp26 = `FFFFFF`.
      WHEN `RED`.
        temp26 = `FF0000`.
      WHEN `GREEN`.
        temp26 = `008000`.
      WHEN `BLUE`.
        temp26 = `0000FF`.
      WHEN `GRAY`.
        temp26 = `808080`.
      WHEN `GREY`.
        temp26 = `808080`.
      WHEN `SILVER`.
        temp26 = `C0C0C0`.
      WHEN `YELLOW`.
        temp26 = `FFFF00`.
      WHEN `ORANGE`.
        temp26 = `FFA500`.
      WHEN `NAVY`.
        temp26 = `000080`.
      WHEN `MAROON`.
        temp26 = `800000`.
      WHEN `PURPLE`.
        temp26 = `800080`.
      WHEN `TEAL`.
        temp26 = `008080`.
      WHEN OTHERS.
        temp26 = ``.
    ENDCASE.
    result = temp26.

  ENDMETHOD.

  METHOD align_value.

    DATA lv_align TYPE string.
    DATA temp27 TYPE string.
    lv_align = style_value( style = attribute( attrs = attrs
                                                     name  = `style` )
                                  name  = `text-align` ).
    IF lv_align IS INITIAL.
      lv_align = to_lower( attribute( attrs = attrs
                                      name  = `align` ) ).
    ENDIF.
    CASE lv_align.
      WHEN `left`.
        temp27 = `L`.
      WHEN `center`.
        temp27 = `C`.
      WHEN `right`.
        temp27 = `R`.
      WHEN `justify`.
        temp27 = `J`.
      WHEN OTHERS.
        temp27 = ``.
    ENDCASE.
    result = temp27.

  ENDMETHOD.

  METHOD collapse.

    result = replace( val  = val
                      sub  = |\r|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\n|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\t|
                      with = ` `
                      occ  = 0 ).
    IF result IS INITIAL OR result NA ` `.
      RETURN.
    ENDIF.
    " between two marks the blanks at both ends are kept, as one each
    result = condense( |x{ result }x| ).
    result = substring( val = result
                        off = 1
                        len = strlen( result ) - 2 ).

  ENDMETHOD.

  METHOD entities.

    DATA lv_off  TYPE i.
    DATA lv_amp  TYPE i.
    DATA lv_semi TYPE i.
    DATA lv_name TYPE string.
    DATA lv_code TYPE i.
    DATA lv_x    TYPE x LENGTH 4.
    DATA lv_named TYPE string.
    DATA lv_len TYPE i.
          DATA lv_hex TYPE string.
          DATA lv_digits TYPE string.
          DATA lv_at TYPE i.
            DATA lv_value TYPE string.

    IF val NA `&`.
      result = val.
      RETURN.
    ENDIF.

    " the entities that are named here; any other stays as it is written
    lv_named = ` amp=38 lt=60 gt=62 quot=34 apos=39 nbsp=160 euro=8364 copy=169 reg=174 trade=8482 ` &&
                     `ndash=8211 mdash=8212 hellip=8230 laquo=171 raquo=187 bull=8226 middot=183 deg=176 ` &&
                     `sect=167 para=182 times=215 divide=247 plusmn=177 frac12=189 pound=163 yen=165 cent=162 ` &&
                     `lsquo=8216 rsquo=8217 ldquo=8220 rdquo=8221 bdquo=8222 sbquo=8218 ` &&
                     `auml=228 ouml=246 uuml=252 Auml=196 Ouml=214 Uuml=220 szlig=223 ` &&
                     `eacute=233 egrave=232 ecirc=234 agrave=224 aacute=225 acirc=226 ccedil=231 ` &&
                     `iacute=237 oacute=243 uacute=250 ntilde=241 aring=229 oslash=248 aelig=230 `.

    lv_len = strlen( val ).
    WHILE lv_off < lv_len.
      lv_amp = find( val = val
                     sub = `&`
                     off = lv_off ).
      IF lv_amp < 0.
        EXIT.
      ENDIF.
      result = result && substring( val = val
                                    off = lv_off
                                    len = lv_amp - lv_off ).
      lv_off = lv_amp + 1.
      lv_semi = find( val = val
                      sub = `;`
                      off = lv_amp ).
      lv_code = 0.
      IF lv_semi > lv_amp + 1 AND lv_semi - lv_amp <= 10.
        lv_name = substring( val = val
                             off = lv_amp + 1
                             len = lv_semi - lv_amp - 1 ).
        IF strlen( lv_name ) > 2 AND to_lower( substring( val = lv_name
                                                          len = 2 ) ) = `#x`.
          " in hex, up to eight digits
          lv_hex = to_upper( substring( val = lv_name
                                              off = 2 ) ).
          IF lv_hex CO `0123456789ABCDEF` AND strlen( lv_hex ) <= 6.
            lv_hex = repeat( val = `0`
                             occ = 8 - strlen( lv_hex ) ) && lv_hex.
            lv_x = lv_hex.
            lv_code = lv_x.
          ENDIF.
        ELSEIF strlen( lv_name ) > 1 AND substring( val = lv_name
                                                   len = 1 ) = `#`.
          lv_digits = substring( val = lv_name
                                       off = 1 ).
          IF lv_digits CO `0123456789` AND strlen( lv_digits ) <= 7.
            lv_code = lv_digits.
          ENDIF.
        ELSE.
          lv_at = find( val  = lv_named
                              sub  = | { lv_name }=|
                              case = abap_true ).
          IF lv_at >= 0 AND lv_name CO `abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789`.
            lv_value = substring( val = lv_named
                                        off = lv_at + strlen( lv_name ) + 2 ).
            lv_value = substring_before( val = lv_value
                                         sub = ` ` ).
            lv_code = lv_value.
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_code > 0 AND lv_code <= 1114111.
        result = result && zabaputil_cl_util_pdf_font_std=>char( lv_code ).
        lv_off = lv_semi + 1.
      ELSE.
        result = result && `&`.
      ENDIF.
    ENDWHILE.
    IF lv_off < lv_len.
      result = result && substring( val = val
                                    off = lv_off ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
