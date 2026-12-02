CLASS zabaputil_cl_util_pdf_page DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " One page: every method draws at the position it is given and adds
    " the operators to the content stream of the page. Nothing flows and
    " nothing breaks here - zabaputil_cl_util_pdf_layout does that on top.
    "
    " Coordinates are in the unit of the document (points, mm, cm, inch),
    " measured from the top left corner of the page, y downwards. A font
    " size is always in points. Colours are `RRGGBB` in hex, with or
    " without a leading `#`.

    "! A page is created by zabaputil_cl_util_pdf=&gt;add_page
    "! @parameter width  | the width of the page in points
    "! @parameter height | the height of the page in points
    "! @parameter scale  | points per unit of the document
    METHODS constructor
      IMPORTING
        width  TYPE numeric
        height TYPE numeric
        scale  TYPE numeric.

    "! The width of the page, in the unit of the document
    METHODS width
      RETURNING
        VALUE(result) TYPE f.

    "! The height of the page, in the unit of the document
    METHODS height
      RETURNING
        VALUE(result) TYPE f.

    "! The font and size of the texts that follow
    "! @parameter font | from zabaputil_cl_util_pdf=&gt;font or =&gt;font_ttf
    "! @parameter size | the font size in points
    METHODS set_font
      IMPORTING
        font          TYPE REF TO zabaputil_if_util_pdf_font
        size          TYPE numeric DEFAULT 12
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The colour of the texts that follow
    METHODS set_text_color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The colour shapes are filled with
    METHODS set_fill_color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The colour of lines and outlines
    METHODS set_draw_color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The width of lines and outlines, in points
    METHODS set_line_width
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A dash pattern for lines and outlines, in points; without a
    "! parameter the lines are solid again
    "! @parameter dash | the length of a dash
    "! @parameter gap  | the length of a gap; 0 for as long as the dash
    METHODS set_dash
      IMPORTING
        dash          TYPE numeric DEFAULT 0
        gap           TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! One line of text. Nothing is wrapped. Hebrew and Arabic are drawn
    "! from right to left, Arabic letters in the forms they take beside
    "! their neighbours (zabaputil_cl_util_pdf_bidi)
    "! @parameter x     | where the text starts (align L), is centred (C) or ends (R)
    "! @parameter y     | the baseline of the text
    "! @parameter val   | the text
    "! @parameter align | L, C or R
    "! @parameter bidi  | abap_false: the text is in the order it is drawn
    "!                    in already, and is written as it is
    METHODS text
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        val           TYPE clike
        align         TYPE clike DEFAULT `L`
        bidi          TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The width of a text in the current font, in the unit of the document
    METHODS text_width
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE f.

    "! A straight line
    METHODS line
      IMPORTING
        x1            TYPE numeric
        y1            TYPE numeric
        x2            TYPE numeric
        y2            TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A rectangle
    "! @parameter x     | the left edge
    "! @parameter y     | the top edge
    "! @parameter w     | the width
    "! @parameter h     | the height
    "! @parameter style | D outline, F filled, DF both
    METHODS rect
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
        style         TYPE clike DEFAULT `D`
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! An ellipse; a circle when both radii are the same
    "! @parameter x     | the centre
    "! @parameter y     | the centre
    "! @parameter rx    | the horizontal radius
    "! @parameter ry    | the vertical radius; 0 for the same as rx
    "! @parameter style | D outline, F filled, DF both
    METHODS ellipse
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        rx            TYPE numeric
        ry            TYPE numeric DEFAULT 0
        style         TYPE clike DEFAULT `D`
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! An image. With one of w and h the other follows from the
    "! proportions of the image, with none of them a pixel is one point
    "! @parameter image | from zabaputil_cl_util_pdf=&gt;image
    "! @parameter x     | the left edge
    "! @parameter y     | the top edge
    "! @parameter w     | the width, 0 to derive it
    "! @parameter h     | the height, 0 to derive it
    METHODS image
      IMPORTING
        image         TYPE REF TO zabaputil_cl_util_pdf_image
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! An area that opens a web address when it is clicked. It draws
    "! nothing - put it over a text or an image
    "! @parameter x   | the left edge
    "! @parameter y   | the top edge
    "! @parameter w   | the width
    "! @parameter h   | the height
    "! @parameter url | the address, 7-bit ASCII (percent-encode the rest)
    "! @parameter alt | on a tagged page: what the link leads to, for a
    "!                  reader that cannot see it; the address without
    METHODS link
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
        url           TYPE clike
        alt           TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    " a link to a place in the document: its area and where it leads
    TYPES:
      BEGIN OF ty_s_goto,
        "! the area, in points: left bottom right top
        rect TYPE string,
        page TYPE i,
        "! from the top of the target page, in the unit of the document
        y    TYPE f,
        "! on a tagged page: the Link element of the structure
        element TYPE i,
      END OF ty_s_goto.
    TYPES ty_t_element TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    TYPES ty_t_goto TYPE STANDARD TABLE OF ty_s_goto WITH DEFAULT KEY.

    "! An area that leads to a page of the document when it is clicked -
    "! a table of contents. It draws nothing
    "! @parameter page     | the number of the page, from 1
    "! @parameter target_y | the place on that page, from its top
    METHODS link_page
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
        page          TYPE i
        target_y      TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The links to pages of the document
    METHODS gotos
      RETURNING
        VALUE(result) TYPE ty_t_goto.

    "! Operators of the PDF content stream, added as they are - for what
    "! this class has no method for
    METHODS raw
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! Keep the graphics state - colours, line width, rotation, clipping,
    "! transparency - to come back to it with restore( )
    METHODS save
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! Back to the graphics state of the last save( )
    METHODS restore
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! Everything that follows is turned around a point - until restore( )
    "! @parameter angle | in degrees, counter-clockwise
    "! @parameter x     | the point it turns around
    "! @parameter y     | the point it turns around
    METHODS rotate
      IMPORTING
        angle         TYPE numeric
        x             TYPE numeric
        y             TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! Everything that follows is drawn inside this rectangle only - until
    "! restore( )
    METHODS clip_rect
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! How opaque what follows is: 1 opaque, 0 invisible - until restore( )
    "! or the next call
    "! @parameter fill   | of fillings and texts
    "! @parameter stroke | of lines and outlines; -1 for the same as fill
    METHODS set_alpha
      IMPORTING
        fill          TYPE numeric
        stroke        TYPE numeric DEFAULT -1
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A rectangle with rounded corners
    "! @parameter r     | the radius of the corners
    "! @parameter style | D outline, F filled, DF both
    METHODS rounded_rect
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
        r             TYPE numeric
        style         TYPE clike DEFAULT `D`
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A free path: move_to( ) starts it (or a part of it), line_to( ) and
    "! curve_to( ) go on, close_path( ) goes back to the start of the part,
    "! draw_path( ) draws all of it
    METHODS move_to
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    METHODS line_to
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A Bezier curve to x3, y3 with the control points x1, y1 and x2, y2
    METHODS curve_to
      IMPORTING
        x1            TYPE numeric
        y1            TYPE numeric
        x2            TYPE numeric
        y2            TYPE numeric
        x3            TYPE numeric
        y3            TYPE numeric
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    METHODS close_path
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! @parameter style | D outline, F filled, DF both
    METHODS draw_path
      IMPORTING
        style         TYPE clike DEFAULT `D`
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! One line of text, turned around its start - a watermark, a label
    "! along an edge
    "! @parameter x     | where the text starts
    "! @parameter y     | the baseline
    "! @parameter angle | in degrees, counter-clockwise
    "! @parameter align | L, C or R: the text starts, is centred or ends at x, y
    METHODS text_rotated
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        val           TYPE clike
        angle         TYPE numeric
        align         TYPE clike DEFAULT `L`
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    " a field of a fillable form
    TYPES:
      BEGIN OF ty_s_field,
        "! T a text, C a check box
        kind    TYPE c LENGTH 1,
        name    TYPE string,
        value   TYPE string,
        checked TYPE abap_bool,
        "! the area in points: left bottom right top
        rect    TYPE string,
        "! width and height in points
        width   TYPE f,
        height  TYPE f,
        size    TYPE f,
      END OF ty_s_field.
    TYPES ty_t_field TYPE STANDARD TABLE OF ty_s_field WITH DEFAULT KEY.

    "! A text field of a fillable form, in Helvetica
    "! @parameter name  | the name of the field, unique in the document
    "! @parameter value | what it holds to begin with
    "! @parameter size  | the font size in points
    METHODS field_text
      IMPORTING
        name          TYPE clike
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        h             TYPE numeric
        value         TYPE clike OPTIONAL
        size          TYPE numeric DEFAULT 10
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A check box of a fillable form, a square of the side w
    METHODS field_checkbox
      IMPORTING
        name          TYPE clike
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric
        checked       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The fields of the form on this page
    METHODS fields
      RETURNING
        VALUE(result) TYPE ty_t_field.

    "! A page of another PDF file, from zabaputil_cl_util_pdf=>import_page, in
    "! the box x, y, w, h - stretched to it
    "! @parameter w | 0 for its own width, or what its height makes of it
    "! @parameter h | 0 for its own height, or what its width makes of it
    METHODS place
      IMPORTING
        page          TYPE REF TO zabaputil_cl_util_pdf_reader
        x             TYPE numeric DEFAULT 0
        y             TYPE numeric DEFAULT 0
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! A page of another PDF file under everything on this page - a
    "! letterhead: at the top left corner, in its own size
    METHODS background
      IMPORTING
        page          TYPE REF TO zabaputil_cl_util_pdf_reader
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The page belongs to a tagged document (zabaputil_cl_util_pdf=&gt;set_pdfua):
    "! from now on what is drawn between tag_begin( ) and tag_end( ) is
    "! content of the structure, everything else an artifact - a line, a
    "! frame, a page number, nothing a screen reader reads out
    METHODS set_structure
      IMPORTING
        val TYPE REF TO zabaputil_cl_util_pdf_struct.

    "! What is drawn from now on, until tag_end( ), is content of an element
    "! of the structure - on a page that is not tagged this does nothing.
    "! Inside another tag_begin( ) it adds nothing: the content is the outer one's
    "! @parameter tag | a new element of this type below the open one: P, H1, Figure, ...
    "! @parameter id  | or an element there is (zabaputil_cl_util_pdf_struct=&gt;add) -
    "!                  a paragraph that goes on on this page, the cell of a table;
    "!                  without tag and id the open element
    "! @parameter alt | of a new element: what it shows - a Figure needs it
    METHODS tag_begin
      IMPORTING
        tag           TYPE clike OPTIONAL
        id            TYPE i DEFAULT 0
        alt           TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The end of the content tag_begin( ) started
    METHODS tag_end
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_pdf_page.

    "! The elements of the structure the link annotations belong to, a row
    "! per row of annotations( ) - empty on a page that is not tagged
    METHODS annotation_elements
      RETURNING
        VALUE(result) TYPE ty_t_element.

    "! The transparencies the page uses, by the names of their graphics
    "! states - `GS500 0.5 0.5` - for the resources of the document
    METHODS alphas
      RETURNING
        VALUE(result) TYPE string_table.

    "! The content stream written so far
    METHODS content
      RETURNING
        VALUE(result) TYPE string.

    "! The link annotations, one dictionary per row
    METHODS annotations
      RETURNING
        VALUE(result) TYPE string_table.

    "! The width of the page in points
    METHODS width_pt
      RETURNING
        VALUE(result) TYPE f.

    "! The height of the page in points
    METHODS height_pt
      RETURNING
        VALUE(result) TYPE f.

  PROTECTED SECTION.

  PRIVATE SECTION.

    DATA mv_width      TYPE f.
    DATA mv_height     TYPE f.
    DATA mv_scale      TYPE f.
    " the operators, one per line: joined when the content is asked for, a
    " string that grows by every operator is copied again and again
    DATA mt_content    TYPE string_table.
    DATA mt_annotation TYPE string_table.
    DATA mt_alpha      TYPE string_table.
    DATA mt_goto       TYPE ty_t_goto.
    DATA mt_field      TYPE ty_t_field.
    DATA mo_font       TYPE REF TO zabaputil_if_util_pdf_font.
    DATA mv_font_size  TYPE f.
    " the colours as operands, `0 0 0`: text and fill share one operator in
    " PDF (rg), so a text in another colour than the fill is bracketed
    DATA mv_text_color TYPE string.
    DATA mv_fill_color TYPE string.
    " the fill colour at every save( ) not yet restored: restore( ) puts the
    " graphics state back, and with it the colour text( ) compares with
    DATA mt_fill_saved TYPE string_table.
    " tagged: the structure of the document, how deep in tag_begin( ), the
    " next identifier of marked content, and whether an artifact is open
    DATA mo_struct     TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA mv_marked     TYPE i.
    DATA mv_mcid       TYPE i.
    DATA mv_artifact   TYPE abap_bool.
    DATA mt_annotation_element TYPE ty_t_element.

    METHODS emit
      IMPORTING
        val TYPE string.

    "! An operator that draws nothing - a colour, a line width, q and Q:
    "! on a tagged page it is no reason to start an artifact
    METHODS emit_state
      IMPORTING
        val TYPE string.

    "! Close the artifact that is open on a tagged page
    METHODS artifact_end.

    "! A horizontal position in points
    METHODS px
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    "! A vertical position in points, counted from the bottom as PDF does
    METHODS py
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    "! A length in points
    METHODS pl
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    "! `RRGGBB` as three operands between 0 and 1
    METHODS color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The painting operator of a style: S stroke, f fill, B both
    METHODS paint
      IMPORTING
        style         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabaputil_cl_util_pdf_page IMPLEMENTATION.

  METHOD constructor.

    mv_width = width.
    mv_height = height.
    mv_scale = scale.
    IF mv_scale <= 0.
      mv_scale = 1.
    ENDIF.
    mv_font_size = 12.
    mv_text_color = `0 0 0`.
    mv_fill_color = `0 0 0`.

  ENDMETHOD.

  METHOD width.

    result = mv_width / mv_scale.

  ENDMETHOD.

  METHOD height.

    result = mv_height / mv_scale.

  ENDMETHOD.

  METHOD width_pt.

    result = mv_width.

  ENDMETHOD.

  METHOD height_pt.

    result = mv_height.

  ENDMETHOD.

  METHOD emit.

    " tagged: what is no content of the structure is an artifact - one for
    " everything drawn in a row, so that the operators of a path stay together
    IF mo_struct IS BOUND AND mv_marked = 0 AND mv_artifact = abap_false.
      INSERT `/Artifact BMC` INTO TABLE mt_content.
      mv_artifact = abap_true.
    ENDIF.
    INSERT val INTO TABLE mt_content.

  ENDMETHOD.

  METHOD emit_state.

    INSERT val INTO TABLE mt_content.

  ENDMETHOD.

  METHOD artifact_end.

    IF mv_artifact = abap_true.
      INSERT `EMC` INTO TABLE mt_content.
      mv_artifact = abap_false.
    ENDIF.

  ENDMETHOD.

  METHOD set_structure.

    mo_struct = val.

  ENDMETHOD.

  METHOD tag_begin.
    DATA lv_element LIKE id.
    DATA temp17 LIKE LINE OF mt_content.

    result = me.
    IF mo_struct IS NOT BOUND.
      RETURN.
    ENDIF.
    mv_marked = mv_marked + 1.
    IF mv_marked > 1.
      RETURN.
    ENDIF.
    artifact_end( ).

    lv_element = id.
    IF lv_element < 1 AND tag IS NOT INITIAL.
      lv_element = mo_struct->add( tag = tag
                                   alt = alt ).
    ELSEIF lv_element < 1.
      lv_element = mo_struct->current( ).
    ENDIF.
    mo_struct->content( id   = lv_element
                        page = me
                        mcid = mv_mcid ).
    temp17 = |/{ mo_struct->tag( lv_element ) } << /MCID { mv_mcid } >> BDC|.
    INSERT temp17 INTO TABLE mt_content.
    mv_mcid = mv_mcid + 1.

  ENDMETHOD.

  METHOD tag_end.

    result = me.
    IF mo_struct IS NOT BOUND OR mv_marked = 0.
      RETURN.
    ENDIF.
    mv_marked = mv_marked - 1.
    IF mv_marked = 0.
      INSERT `EMC` INTO TABLE mt_content.
    ENDIF.

  ENDMETHOD.

  METHOD annotation_elements.

    result = mt_annotation_element.

  ENDMETHOD.

  METHOD px.

    DATA lv_val TYPE f.

    lv_val = val.
    result = zabaputil_cl_util_pdf_writer=>num( lv_val * mv_scale ).

  ENDMETHOD.

  METHOD py.

    DATA lv_val TYPE f.

    lv_val = val.
    result = zabaputil_cl_util_pdf_writer=>num( mv_height - lv_val * mv_scale ).

  ENDMETHOD.

  METHOD pl.

    DATA lv_val TYPE f.

    lv_val = val.
    result = zabaputil_cl_util_pdf_writer=>num( lv_val * mv_scale ).

  ENDMETHOD.

  METHOD color.

    DATA lv_hex   TYPE string.
    DATA lv_x     TYPE x LENGTH 3.
    DATA lv_part  TYPE i.
    DATA lv_share TYPE f.
    DATA lv_off   TYPE i.

    lv_hex = to_upper( val ).
    IF strlen( lv_hex ) = 7 AND lv_hex(1) = `#`.
      lv_hex = substring( val = lv_hex
                          off = 1 ).
    ENDIF.
    IF strlen( lv_hex ) <> 6 OR lv_hex CN `0123456789ABCDEF`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = |PDF: { val } is not a colour (RRGGBB in hex)|.
    ENDIF.

    lv_x = lv_hex.
    DO 3 TIMES.
      lv_off = sy-index - 1.
      lv_part = lv_x+lv_off(1).
      lv_share = lv_part / 255.
      IF sy-index > 1.
        result = result && ` `.
      ENDIF.
      result = result && zabaputil_cl_util_pdf_writer=>num( lv_share ).
    ENDDO.

  ENDMETHOD.

  METHOD paint.

    DATA lv_style TYPE string.
    lv_style = to_upper( style ).
    CASE lv_style.
      WHEN `F`.
        result = `f`.
      WHEN `DF` OR `FD` OR `B`.
        result = `B`.
      WHEN OTHERS.
        result = `S`.
    ENDCASE.

  ENDMETHOD.

  METHOD set_font.

    mo_font = font.
    mv_font_size = size.
    result = me.

  ENDMETHOD.

  METHOD set_text_color.

    mv_text_color = color( val ).
    result = me.

  ENDMETHOD.

  METHOD set_fill_color.

    mv_fill_color = color( val ).
    emit_state( |{ mv_fill_color } rg| ).
    result = me.

  ENDMETHOD.

  METHOD set_draw_color.

    emit_state( |{ color( val ) } RG| ).
    result = me.

  ENDMETHOD.

  METHOD set_line_width.

    emit_state( |{ zabaputil_cl_util_pdf_writer=>num( val ) } w| ).
    result = me.

  ENDMETHOD.

  METHOD set_dash.

    DATA lv_dash TYPE f.
    DATA lv_gap  TYPE f.

    lv_dash = dash.
    lv_gap = gap.
    IF lv_dash <= 0.
      emit_state( `[] 0 d` ).
    ELSE.
      IF lv_gap <= 0.
        lv_gap = lv_dash.
      ENDIF.
      emit_state( |[{ zabaputil_cl_util_pdf_writer=>num( lv_dash ) } { zabaputil_cl_util_pdf_writer=>num( lv_gap ) }] 0 d| ).
    ENDIF.
    result = me.

  ENDMETHOD.

  METHOD text_width.

    IF mo_font IS NOT BOUND.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: set a font before a text is measured or written (set_font)`.
    ENDIF.
    " Arabic is measured in the forms it is drawn in
    IF zabaputil_cl_util_pdf_bidi=>has_rtl( val ) = abap_true.
      result = mo_font->width( val  = zabaputil_cl_util_pdf_bidi=>visual( zabaputil_cl_util_pdf_bidi=>shape( val ) )
                               size = mv_font_size ) / mv_scale.
      RETURN.
    ENDIF.
    result = mo_font->width( val  = val
                             size = mv_font_size ) / mv_scale.

  ENDMETHOD.

  METHOD text.

    DATA lv_x    TYPE f.
    DATA lv_show TYPE string.
    DATA temp18 TYPE string.
    DATA lv_text LIKE temp18.
    DATA lv_align TYPE string.
    DATA lo_std TYPE REF TO zabaputil_cl_util_pdf_font_std.
      DATA lt_part TYPE zabaputil_cl_util_pdf_font_std=>ty_t_part.
      FIELD-SYMBOLS <temp19> LIKE LINE OF lt_part.
      DATA temp20 LIKE sy-tabix.
        DATA ls_part LIKE LINE OF lt_part.
          DATA temp21 TYPE REF TO zabaputil_if_util_pdf_font.
          DATA lo_font LIKE temp21.

    result = me.
    IF mo_font IS NOT BOUND.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: set a font before a text is measured or written (set_font)`.
    ENDIF.

    temp18 = val.
    lv_text = temp18.
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.

    " Hebrew or Arabic: the letters in their forms, the line in the order
    " it is drawn in - what a viewer expects, which puts the text it
    " copies or searches back into the order it is read in
    IF bidi = abap_true AND zabaputil_cl_util_pdf_bidi=>has_rtl( lv_text ) = abap_true.
      lv_text = zabaputil_cl_util_pdf_bidi=>visual( zabaputil_cl_util_pdf_bidi=>shape( lv_text ) ).
      IF lv_text IS INITIAL.
        RETURN.
      ENDIF.
    ENDIF.

    lv_x = x.
    lv_align = to_upper( align ).
    CASE lv_align.
      WHEN `R`.
        lv_x = lv_x - mo_font->width( val  = lv_text
                                      size = mv_font_size ) / mv_scale.
      WHEN `C`.
        lv_x = lv_x - mo_font->width( val  = lv_text
                                      size = mv_font_size ) / mv_scale / 2.
    ENDCASE.

    " a standard font with a fallback font: the characters it does not
    " have are written in the other one, piece by piece
    TRY.
        lo_std ?= mo_font.
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.
    IF lo_std IS BOUND AND lo_std->fallback( ) IS BOUND.
      lt_part = lo_std->parts( lv_text ).
      IF NOT ( lines( lt_part ) > 1 ).
        temp20 = sy-tabix.
        READ TABLE lt_part INDEX 1 ASSIGNING <temp19>.
        sy-tabix = temp20.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lines( lt_part ) > 1 OR <temp19>-fallback = abap_true.
        LOOP AT lt_part INTO ls_part.
          IF ls_part-fallback = abap_true.
            temp21 = lo_std->fallback( ).
          ELSE.
            temp21 = mo_font.
          ENDIF.
          lo_font = temp21.
          lv_show = |BT /{ lo_font->resource( ) } { zabaputil_cl_util_pdf_writer=>num( mv_font_size ) } Tf | &&
                    |{ px( lv_x ) } { py( y ) } Td { lo_font->encode( ls_part-text ) } Tj ET|.
          IF mv_text_color = mv_fill_color.
            emit( lv_show ).
          ELSE.
            emit( |q { mv_text_color } rg { lv_show } Q| ).
          ENDIF.
          lv_x = lv_x + lo_font->width( val  = ls_part-text
                                        size = mv_font_size ) / mv_scale.
        ENDLOOP.
        RETURN.
      ENDIF.
    ENDIF.

    lv_show = |BT /{ mo_font->resource( ) } { zabaputil_cl_util_pdf_writer=>num( mv_font_size ) } Tf | &&
              |{ px( lv_x ) } { py( y ) } Td { mo_font->encode( lv_text ) } Tj ET|.
    IF mv_text_color = mv_fill_color.
      emit( lv_show ).
    ELSE.
      emit( |q { mv_text_color } rg { lv_show } Q| ).
    ENDIF.

  ENDMETHOD.

  METHOD link_page.

    DATA lv_x TYPE f.
    DATA lv_y TYPE f.
    DATA lv_w TYPE f.
    DATA lv_h TYPE f.
    DATA lv_element TYPE i.
    DATA temp22 TYPE zabaputil_cl_util_pdf_page=>ty_s_goto.

    lv_x = x.
    lv_y = y.
    lv_w = w.
    lv_h = h.
    IF mo_struct IS BOUND.
      lv_element = mo_struct->add( `Link` ).
    ENDIF.
    CLEAR temp22.
    temp22-rect = |{ px( lv_x ) } { py( lv_y + lv_h ) } { px( lv_x + lv_w ) } { py( lv_y ) }|.
    temp22-page = page.
    temp22-y = target_y.
    temp22-element = lv_element.
    INSERT temp22 INTO TABLE mt_goto.
    result = me.

  ENDMETHOD.

  METHOD gotos.

    result = mt_goto.

  ENDMETHOD.

  METHOD field_text.

    DATA ls_field TYPE ty_s_field.
    DATA lv_x     TYPE f.
    DATA lv_y     TYPE f.
    DATA lv_w     TYPE f.
    DATA lv_h     TYPE f.

    lv_x = x.
    lv_y = y.
    lv_w = w.
    lv_h = h.
    ls_field-kind = `T`.
    ls_field-name = name.
    ls_field-value = value.
    ls_field-size = size.
    ls_field-rect = |{ px( lv_x ) } { py( lv_y + lv_h ) } { px( lv_x + lv_w ) } { py( lv_y ) }|.
    ls_field-width = lv_w * mv_scale.
    ls_field-height = lv_h * mv_scale.
    INSERT ls_field INTO TABLE mt_field.
    result = me.

  ENDMETHOD.

  METHOD field_checkbox.

    DATA ls_field TYPE ty_s_field.
    DATA lv_x     TYPE f.
    DATA lv_y     TYPE f.
    DATA lv_w     TYPE f.

    lv_x = x.
    lv_y = y.
    lv_w = w.
    ls_field-kind = `C`.
    ls_field-name = name.
    ls_field-checked = checked.
    ls_field-rect = |{ px( lv_x ) } { py( lv_y + lv_w ) } { px( lv_x + lv_w ) } { py( lv_y ) }|.
    ls_field-width = lv_w * mv_scale.
    ls_field-height = lv_w * mv_scale.
    INSERT ls_field INTO TABLE mt_field.
    result = me.

  ENDMETHOD.

  METHOD fields.

    result = mt_field.

  ENDMETHOD.

  METHOD place.

    DATA lv_w  TYPE f.
    DATA lv_h  TYPE f.
    DATA lv_sx TYPE f.
    DATA lv_sy TYPE f.
    DATA lv_y  TYPE f.
    DATA temp23 TYPE f.

    " in points: the size asked for, or the page's own
    lv_w = w.
    lv_h = h.
    lv_w = lv_w * mv_scale.
    lv_h = lv_h * mv_scale.
    IF lv_w <= 0 AND lv_h <= 0.
      lv_w = page->width( ).
      lv_h = page->height( ).
    ELSEIF lv_w <= 0.
      lv_w = lv_h * page->width( ) / page->height( ).
    ELSEIF lv_h <= 0.
      lv_h = lv_w * page->height( ) / page->width( ).
    ENDIF.
    lv_sx = lv_w / page->width( ).
    lv_sy = lv_h / page->height( ).
    lv_y = y.
    lv_y = mv_height - lv_y * mv_scale - lv_h.

    " the box of the page moved to the lower left corner of the place
    temp23 = x.
    emit( |q { zabaputil_cl_util_pdf_writer=>num( lv_sx ) } 0 0 { zabaputil_cl_util_pdf_writer=>num( lv_sy ) } | &&
          |{ zabaputil_cl_util_pdf_writer=>num( temp23 * mv_scale - page->origin_x( ) * lv_sx ) } | &&
          |{ zabaputil_cl_util_pdf_writer=>num( lv_y - page->origin_y( ) * lv_sy ) } cm /{ page->resource( ) } Do Q| ).
    result = me.

  ENDMETHOD.

  METHOD background.

    " drawn first: what the page draws covers it. Tagged, it is an
    " artifact of its own in front - whatever is open at the end of the
    " page stays open there
    DATA lt_content LIKE mt_content.
    DATA lv_artifact LIKE mv_artifact.
    DATA lv_marked LIKE mv_marked.
    lt_content = mt_content.
    lv_artifact = mv_artifact.
    lv_marked = mv_marked.
    CLEAR mt_content.
    mv_artifact = abap_false.
    mv_marked = 0.
    place( page ).
    artifact_end( ).
    INSERT LINES OF lt_content INTO TABLE mt_content.
    mv_artifact = lv_artifact.
    mv_marked = lv_marked.
    result = me.

  ENDMETHOD.

  METHOD save.

    INSERT mv_fill_color INTO TABLE mt_fill_saved.
    " tagged: q and Q stand outside an artifact, whatever is between them
    artifact_end( ).
    emit_state( `q` ).
    result = me.

  ENDMETHOD.

  METHOD restore.

    DATA lv_saved TYPE i.
      FIELD-SYMBOLS <temp24> LIKE LINE OF mt_fill_saved.
      DATA temp25 LIKE sy-tabix.
    lv_saved = lines( mt_fill_saved ).
    IF lv_saved > 0.
      temp25 = sy-tabix.
      READ TABLE mt_fill_saved INDEX lv_saved ASSIGNING <temp24>.
      sy-tabix = temp25.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      mv_fill_color = <temp24>.
      DELETE mt_fill_saved INDEX lv_saved.
    ENDIF.
    artifact_end( ).
    emit_state( `Q` ).
    result = me.

  ENDMETHOD.

  METHOD rotate.

    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.
    DATA lv_x   TYPE f.
    DATA lv_y   TYPE f.

    " around the point, in the points of the page with y upwards
    lv_rad = angle.
    lv_rad = lv_rad * '3.14159265358979' / 180.
    lv_cos = cos( lv_rad ).
    lv_sin = sin( lv_rad ).
    lv_x = x.
    lv_x = lv_x * mv_scale.
    lv_y = y.
    lv_y = mv_height - lv_y * mv_scale.
    emit_state( |{ zabaputil_cl_util_pdf_writer=>num( lv_cos ) } { zabaputil_cl_util_pdf_writer=>num( lv_sin ) } | &&
          |{ zabaputil_cl_util_pdf_writer=>num( 0 - lv_sin ) } { zabaputil_cl_util_pdf_writer=>num( lv_cos ) } | &&
          |{ zabaputil_cl_util_pdf_writer=>num( lv_x - lv_cos * lv_x + lv_sin * lv_y ) } | &&
          |{ zabaputil_cl_util_pdf_writer=>num( lv_y - lv_sin * lv_x - lv_cos * lv_y ) } cm| ).
    result = me.

  ENDMETHOD.

  METHOD clip_rect.

    DATA lv_y TYPE f.
    DATA lv_h TYPE f.

    lv_y = y.
    lv_h = h.
    emit( |{ px( x ) } { py( lv_y + lv_h ) } { pl( w ) } { pl( h ) } re W n| ).
    result = me.

  ENDMETHOD.

  METHOD set_alpha.

    DATA lv_fill        TYPE f.
    DATA lv_stroke      TYPE f.
    DATA lv_fill_name   TYPE i.
    DATA lv_stroke_name TYPE i.
    DATA lv_name TYPE string.
    DATA lv_entry TYPE string.
    DATA temp26 LIKE sy-subrc.

    lv_fill = nmax( val1 = 0
                    val2 = nmin( val1 = 1
                                 val2 = fill ) ).
    lv_stroke = stroke.
    IF lv_stroke < 0.
      lv_stroke = lv_fill.
    ENDIF.
    lv_stroke = nmax( val1 = 0
                      val2 = nmin( val1 = 1
                                   val2 = lv_stroke ) ).

    " a graphics state per pair of values, named after them
    lv_fill_name = round( val = lv_fill * 1000 dec = 0 ).
    lv_stroke_name = round( val = lv_stroke * 1000 dec = 0 ).
    lv_name = |GS{ lv_fill_name }_{ lv_stroke_name }|.
    lv_entry = |{ lv_name } { zabaputil_cl_util_pdf_writer=>num( lv_fill ) } { zabaputil_cl_util_pdf_writer=>num( lv_stroke ) }|.
    READ TABLE mt_alpha WITH KEY table_line = lv_entry TRANSPORTING NO FIELDS.
    temp26 = sy-subrc.
    IF NOT temp26 = 0.
      INSERT lv_entry INTO TABLE mt_alpha.
    ENDIF.
    emit_state( |/{ lv_name } gs| ).
    result = me.

  ENDMETHOD.

  METHOD alphas.

    result = mt_alpha.

  ENDMETHOD.

  METHOD rounded_rect.

    DATA lv_x  TYPE f.
    DATA lv_y  TYPE f.
    DATA lv_w  TYPE f.
    DATA lv_h  TYPE f.
    DATA lv_r  TYPE f.
    DATA lv_k  TYPE f.
    " the distance of the control points that comes closest to a circle
    CONSTANTS lc_kappa TYPE f VALUE '0.5523'.

    lv_x = x.
    lv_y = y.
    lv_w = w.
    lv_h = h.
    lv_r = r.
    lv_r = nmin( val1 = lv_r
                 val2 = nmin( val1 = lv_w / 2
                              val2 = lv_h / 2 ) ).
    IF lv_r <= 0.
      result = rect( x     = x
                     y     = y
                     w     = w
                     h     = h
                     style = style ).
      RETURN.
    ENDIF.
    lv_k = lv_r * lc_kappa.

    " clockwise on the page from the top edge, a quarter circle per corner
    move_to( x = lv_x + lv_r
             y = lv_y ).
    line_to( x = lv_x + lv_w - lv_r
             y = lv_y ).
    curve_to( x1 = lv_x + lv_w - lv_r + lv_k
              y1 = lv_y
              x2 = lv_x + lv_w
              y2 = lv_y + lv_r - lv_k
              x3 = lv_x + lv_w
              y3 = lv_y + lv_r ).
    line_to( x = lv_x + lv_w
             y = lv_y + lv_h - lv_r ).
    curve_to( x1 = lv_x + lv_w
              y1 = lv_y + lv_h - lv_r + lv_k
              x2 = lv_x + lv_w - lv_r + lv_k
              y2 = lv_y + lv_h
              x3 = lv_x + lv_w - lv_r
              y3 = lv_y + lv_h ).
    line_to( x = lv_x + lv_r
             y = lv_y + lv_h ).
    curve_to( x1 = lv_x + lv_r - lv_k
              y1 = lv_y + lv_h
              x2 = lv_x
              y2 = lv_y + lv_h - lv_r + lv_k
              x3 = lv_x
              y3 = lv_y + lv_h - lv_r ).
    line_to( x = lv_x
             y = lv_y + lv_r ).
    curve_to( x1 = lv_x
              y1 = lv_y + lv_r - lv_k
              x2 = lv_x + lv_r - lv_k
              y2 = lv_y
              x3 = lv_x + lv_r
              y3 = lv_y ).
    close_path( ).
    result = draw_path( style ).

  ENDMETHOD.

  METHOD move_to.

    emit( |{ px( x ) } { py( y ) } m| ).
    result = me.

  ENDMETHOD.

  METHOD line_to.

    emit( |{ px( x ) } { py( y ) } l| ).
    result = me.

  ENDMETHOD.

  METHOD curve_to.

    emit( |{ px( x1 ) } { py( y1 ) } { px( x2 ) } { py( y2 ) } { px( x3 ) } { py( y3 ) } c| ).
    result = me.

  ENDMETHOD.

  METHOD close_path.

    emit( `h` ).
    result = me.

  ENDMETHOD.

  METHOD draw_path.

    emit( paint( style ) ).
    result = me.

  ENDMETHOD.

  METHOD text_rotated.

    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.
    DATA lv_x   TYPE f.
    DATA lv_y   TYPE f.
    DATA lv_off TYPE f.
    DATA temp27 TYPE string.
    DATA lv_text LIKE temp27.
    DATA lv_align TYPE string.
    DATA lv_show TYPE string.

    result = me.
    IF mo_font IS NOT BOUND.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: set a font before a text is measured or written (set_font)`.
    ENDIF.
    temp27 = val.
    lv_text = temp27.
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    IF zabaputil_cl_util_pdf_bidi=>has_rtl( lv_text ) = abap_true.
      lv_text = zabaputil_cl_util_pdf_bidi=>visual( zabaputil_cl_util_pdf_bidi=>shape( lv_text ) ).
      IF lv_text IS INITIAL.
        RETURN.
      ENDIF.
    ENDIF.

    lv_rad = angle.
    lv_rad = lv_rad * '3.14159265358979' / 180.
    lv_cos = cos( lv_rad ).
    lv_sin = sin( lv_rad ).

    " the start of the text, moved back along its direction to centre or end it
    lv_align = to_upper( align ).
    CASE lv_align.
      WHEN `R`.
        lv_off = mo_font->width( val  = lv_text
                                 size = mv_font_size ).
      WHEN `C`.
        lv_off = mo_font->width( val  = lv_text
                                 size = mv_font_size ) / 2.
    ENDCASE.
    lv_x = x.
    lv_x = lv_x * mv_scale - lv_off * lv_cos.
    lv_y = y.
    lv_y = mv_height - lv_y * mv_scale - lv_off * lv_sin.

    lv_show = |BT /{ mo_font->resource( ) } { zabaputil_cl_util_pdf_writer=>num( mv_font_size ) } Tf | &&
                    |{ zabaputil_cl_util_pdf_writer=>num( lv_cos ) } { zabaputil_cl_util_pdf_writer=>num( lv_sin ) } | &&
                    |{ zabaputil_cl_util_pdf_writer=>num( 0 - lv_sin ) } { zabaputil_cl_util_pdf_writer=>num( lv_cos ) } | &&
                    |{ zabaputil_cl_util_pdf_writer=>num( lv_x ) } { zabaputil_cl_util_pdf_writer=>num( lv_y ) } Tm | &&
                    |{ mo_font->encode( lv_text ) } Tj ET|.
    IF mv_text_color = mv_fill_color.
      emit( lv_show ).
    ELSE.
      emit( |q { mv_text_color } rg { lv_show } Q| ).
    ENDIF.

  ENDMETHOD.

  METHOD line.

    emit( |{ px( x1 ) } { py( y1 ) } m { px( x2 ) } { py( y2 ) } l S| ).
    result = me.

  ENDMETHOD.

  METHOD rect.

    DATA lv_y TYPE f.
    DATA lv_h TYPE f.

    " PDF wants the lower left corner
    lv_y = y.
    lv_h = h.
    emit( |{ px( x ) } { py( lv_y + lv_h ) } { pl( w ) } { pl( h ) } re { paint( style ) }| ).
    result = me.

  ENDMETHOD.

  METHOD ellipse.

    DATA lv_cx TYPE f.
    DATA lv_cy TYPE f.
    DATA lv_rx TYPE f.
    DATA lv_ry TYPE f.
    DATA lv_kx TYPE f.
    DATA lv_ky TYPE f.
    " the distance of the control points that comes closest to a circle
    CONSTANTS lc_kappa TYPE f VALUE '0.5523'.
    DATA lv_left TYPE string.
    DATA lv_right TYPE string.
    DATA lv_top TYPE string.
    DATA lv_bottom TYPE string.
    DATA lv_mid_x TYPE string.
    DATA lv_mid_y TYPE string.
    DATA lv_x_minus TYPE string.
    DATA lv_x_plus TYPE string.
    DATA lv_y_minus TYPE string.
    DATA lv_y_plus TYPE string.

    " everything in points, y from the bottom
    lv_cx = x.
    lv_cy = y.
    lv_rx = rx.
    lv_ry = ry.
    IF lv_ry <= 0.
      lv_ry = lv_rx.
    ENDIF.
    lv_cx = lv_cx * mv_scale.
    lv_cy = mv_height - lv_cy * mv_scale.
    lv_rx = lv_rx * mv_scale.
    lv_ry = lv_ry * mv_scale.

    " four cubic Bezier curves, one per quarter
    lv_kx = lv_rx * lc_kappa.
    lv_ky = lv_ry * lc_kappa.

    lv_left = zabaputil_cl_util_pdf_writer=>num( lv_cx - lv_rx ).
    lv_right = zabaputil_cl_util_pdf_writer=>num( lv_cx + lv_rx ).
    lv_top = zabaputil_cl_util_pdf_writer=>num( lv_cy + lv_ry ).
    lv_bottom = zabaputil_cl_util_pdf_writer=>num( lv_cy - lv_ry ).
    lv_mid_x = zabaputil_cl_util_pdf_writer=>num( lv_cx ).
    lv_mid_y = zabaputil_cl_util_pdf_writer=>num( lv_cy ).
    lv_x_minus = zabaputil_cl_util_pdf_writer=>num( lv_cx - lv_kx ).
    lv_x_plus = zabaputil_cl_util_pdf_writer=>num( lv_cx + lv_kx ).
    lv_y_minus = zabaputil_cl_util_pdf_writer=>num( lv_cy - lv_ky ).
    lv_y_plus = zabaputil_cl_util_pdf_writer=>num( lv_cy + lv_ky ).

    emit( |{ lv_right } { lv_mid_y } m | &&
          |{ lv_right } { lv_y_plus } { lv_x_plus } { lv_top } { lv_mid_x } { lv_top } c | &&
          |{ lv_x_minus } { lv_top } { lv_left } { lv_y_plus } { lv_left } { lv_mid_y } c | &&
          |{ lv_left } { lv_y_minus } { lv_x_minus } { lv_bottom } { lv_mid_x } { lv_bottom } c | &&
          |{ lv_x_plus } { lv_bottom } { lv_right } { lv_y_minus } { lv_right } { lv_mid_y } c | &&
          paint( style ) ).
    result = me.

  ENDMETHOD.

  METHOD image.

    DATA lv_w TYPE f.
    DATA lv_h TYPE f.
    DATA lv_y TYPE f.

    result = me.
    IF image IS NOT BOUND.
      RETURN.
    ENDIF.

    lv_w = w.
    lv_h = h.
    IF lv_w <= 0 AND lv_h <= 0.
      lv_w = image->width( ) / mv_scale.
      lv_h = image->height( ) / mv_scale.
    ELSEIF lv_h <= 0.
      lv_h = lv_w * image->height( ) / image->width( ).
    ELSEIF lv_w <= 0.
      lv_w = lv_h * image->width( ) / image->height( ).
    ENDIF.

    " an image is one unit square in its own space: scale it, move it
    lv_y = y.
    emit( |q { pl( lv_w ) } 0 0 { pl( lv_h ) } { px( x ) } { py( lv_y + lv_h ) } cm /{ image->resource( ) } Do Q| ).

  ENDMETHOD.

  METHOD link.

    DATA lv_y TYPE f.
    DATA lv_h TYPE f.
    DATA lv_x TYPE f.
    DATA lv_w TYPE f.
    DATA lv_contents TYPE string.
    DATA temp28 LIKE LINE OF mt_annotation.

    lv_x = x.
    lv_y = y.
    lv_w = w.
    lv_h = h.
    " tagged: the link is an element of the structure, and says what it is
    IF mo_struct IS BOUND.
      lv_contents = alt.
      IF lv_contents IS INITIAL.
        lv_contents = url.
      ENDIF.
      lv_contents = | /Contents <{ zabaputil_cl_util_pdf_writer=>hex_utf16( lv_contents ) }>|.
      INSERT mo_struct->add( `Link` ) INTO TABLE mt_annotation_element.
    ENDIF.
    " the address as a hex string: nothing in it has to be escaped
    temp28 = |<< /Type /Annot /Subtype /Link /Rect [{ px( lv_x ) } { py( lv_y + lv_h ) } | &&
|{ px( lv_x + lv_w ) } { py( lv_y ) }] /Border [0 0 0]{ lv_contents } | &&
|/A << /S /URI /URI <{ zabaputil_cl_util_pdf_writer=>hex( url ) }> >> >>|.
    INSERT temp28 INTO TABLE mt_annotation.
    result = me.

  ENDMETHOD.

  METHOD raw.

    DATA temp29 TYPE string.
    temp29 = val.
    emit( temp29 ).
    result = me.

  ENDMETHOD.

  METHOD content.

    result = concat_lines_of( table = mt_content
                              sep   = |\n| ).
    IF mv_artifact = abap_true.
      result = |{ result }\nEMC|.
    ENDIF.

  ENDMETHOD.

  METHOD annotations.

    result = mt_annotation.

  ENDMETHOD.

ENDCLASS.
