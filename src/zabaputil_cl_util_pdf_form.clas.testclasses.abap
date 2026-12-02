"! An object as the data of a form: what is public is printed, the rest is not
CLASS lcl_data DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_head,
        city TYPE string,
      END OF ty_s_head.

    CONSTANTS c_fixed TYPE string VALUE `constant`.
    CLASS-DATA gv_static TYPE string.
    DATA shown  TYPE string.
    DATA head   TYPE ty_s_head.
    DATA t_rows TYPE string_table.
    DATA other  TYPE REF TO lcl_data.

    METHODS constructor.

  PRIVATE SECTION.

    DATA hidden TYPE string.

ENDCLASS.

CLASS lcl_data IMPLEMENTATION.

  METHOD constructor.
    shown = `visible`.
    hidden = `secret`.
    head-city = `Bonn`.
    gv_static = `static`.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_form DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_item,
        pos  TYPE i,
        text TYPE string,
      END OF ty_s_item.
    TYPES:
      BEGIN OF ty_s_head,
        city TYPE string,
      END OF ty_s_head.
    TYPES:
      BEGIN OF ty_s_data,
        name    TYPE string,
        number  TYPE i,
        head    TYPE ty_s_head,
        t_items TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY,
        logo    TYPE xstring,
      END OF ty_s_data.

    DATA ms_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ms_data TYPE ty_s_data.

    METHODS setup.

    METHODS new_form_defaults       FOR TESTING.
    METHODS resolve_components      FOR TESTING.
    METHODS resolve_unknown_stays   FOR TESTING.
    METHODS resolve_without_data    FOR TESTING.
    METHODS resolve_formats         FOR TESTING.
    METHODS resolve_format_unknown  FOR TESTING.
    METHODS check_consistent_form   FOR TESTING.
    METHODS check_reports_unknown   FOR TESTING.
    METHODS empty_form_one_page     FOR TESTING.
    METHODS page_format             FOR TESTING.
    METHODS flow_text               FOR TESTING.
    METHODS flow_text_placeholders  FOR TESTING.
    METHODS flow_space_and_break    FOR TESTING.
    METHODS flow_rule               FOR TESTING.
    METHODS flow_table_rows         FOR TESTING.
    METHODS flow_table_sample_rows  FOR TESTING.
    METHODS flow_table_no_columns   FOR TESTING.
    METHODS fixed_text_position     FOR TESTING.
    METHODS fixed_text_wraps        FOR TESTING.
    METHODS fixed_first_or_every    FOR TESTING.
    METHODS fixed_line_and_rect     FOR TESTING.
    METHODS image_of_the_form       FOR TESTING.
    METHODS image_from_data         FOR TESTING.
    METHODS header_and_footer       FOR TESTING.
    METHODS title_of_the_document   FOR TESTING.
    METHODS render_file             FOR TESTING.
    METHODS unknown_type_is_skipped FOR TESTING.
    METHODS object_public_attributes FOR TESTING.
    METHODS object_through_reference FOR TESTING.
    METHODS object_table_rows       FOR TESTING.
    METHODS fields_of_a_structure   FOR TESTING.
    METHODS fields_of_an_object     FOR TESTING.
    METHODS fields_stop_at_a_cycle  FOR TESTING.
    METHODS data_sample_of_a_class  FOR TESTING.
    METHODS data_sample_refused     FOR TESTING.
    METHODS form_with_its_data_class FOR TESTING.
    METHODS sample_by_type          FOR TESTING.
    METHODS sample_keeps_what_is_set FOR TESTING.
    METHODS text_of_a_form          FOR TESTING.
    METHODS text_without_initial    FOR TESTING.
    METHODS text_read_tolerantly    FOR TESTING.
    METHODS text_that_is_none       FOR TESTING.
    METHODS form_of_a_data_class    FOR TESTING.
    METHODS print_a_data_class      FOR TESTING.
    METHODS absolute_text_position  FOR TESTING.
    METHODS absolute_has_no_flow    FOR TESTING.
    METHODS absolute_table_position FOR TESTING.
    METHODS absolute_below_a_table  FOR TESTING.
    METHODS absolute_table_pages    FOR TESTING.
    METHODS absolute_pushed_over    FOR TESTING.
    METHODS absolute_every_page     FOR TESTING.
    METHODS absolute_text_grows     FOR TESTING.
    METHODS absolute_text_next_page FOR TESTING.
    METHODS condition_flow          FOR TESTING.
    METHODS condition_absolute      FOR TESTING.
    METHODS hidden_is_not_printed   FOR TESTING.
    METHODS repeat_flow             FOR TESTING.
    METHODS repeat_flow_without_data FOR TESTING.
    METHODS repeat_absolute         FOR TESTING.
    METHODS repeat_absolute_pages   FOR TESTING.
    METHODS check_block_and_condition FOR TESTING.
    METHODS table_options           FOR TESTING.
    METHODS header_footer_areas     FOR TESTING.
    METHODS markup_text             FOR TESTING.
    METHODS justified_fixed_text    FOR TESTING.
    METHODS paragraph_options       FOR TESTING.
    METHODS watermark_and_corners   FOR TESTING.
    METHODS barcode_elements        FOR TESTING.
    METHODS bookmark_headings       FOR TESTING.
    METHODS text_of_new_fields      FOR TESTING.
    METHODS text_keeps_blanks       FOR TESTING.
    METHODS to_absolute_places      FOR TESTING.
    METHODS to_absolute_with_data   FOR TESTING.
    METHODS to_absolute_unchanged   FOR TESTING.
    METHODS barcode_fixed           FOR TESTING.
    METHODS barcode_in_the_flow     FOR TESTING.
    METHODS barcode_absolute        FOR TESTING.
    METHODS barcode_column          FOR TESTING.
    METHODS barcode_readable_gs1    FOR TESTING.
    METHODS barcode_ean13_readable  FOR TESTING.
    METHODS placeholders_of_a_text  FOR TESTING.
    METHODS translate_texts         FOR TESTING.
    METHODS translate_language      FOR TESTING.
    METHODS translate_sums          FOR TESTING.
    METHODS translate_lists_texts   FOR TESTING.
    METHODS translate_printed       FOR TESTING.
    METHODS translate_as_text       FOR TESTING.
    METHODS html_element            FOR TESTING.
    METHODS html_values_are_text    FOR TESTING.
    METHODS html_in_an_absolute_form FOR TESTING.
    METHODS right_to_left_form      FOR TESTING.
    METHODS pdfua_needs             FOR TESTING.
    METHODS pdfua_structure         FOR TESTING.
    METHODS pdfua_absolute          FOR TESTING.
    METHODS pdfua_figures           FOR TESTING.
    METHODS pdfua_as_text           FOR TESTING.

    "! A font with the glyphs of A and B, made for the tests of its class
    METHODS font_format_4
      RETURNING
        VALUE(result) TYPE xstring.

    "! the table of the test data with as many rows as asked for
    METHODS items
      IMPORTING
        val TYPE i.

    " a PNG file of 2 x 2 pixels
    METHODS image_rgb
      RETURNING
        VALUE(result) TYPE xstring.

    "! How often a text is shown on a page, in Helvetica
    METHODS shown
      IMPORTING
        pdf           TYPE REF TO zabaputil_cl_util_pdf
        page          TYPE i
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.

CLASS ltcl_form IMPLEMENTATION.

  METHOD image_rgb.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD setup.
    DATA temp1 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp2 LIKE LINE OF temp1.
    " A4 with 20 mm margins: the flow starts 20 mm from the top and from
    " the left, in Helvetica at 10 points
    ms_form = zabaputil_cl_util_pdf_form=>new_form( ).
    ms_data-name = `Ada`.
    ms_data-number = 4711.
    ms_data-head-city = `Bonn`.
    CLEAR temp1.
    temp2-pos = 10.
    temp2-text = `Nut`.
    INSERT temp2 INTO TABLE temp1.
    temp2-pos = 20.
    temp2-text = `Bolt`.
    INSERT temp2 INTO TABLE temp1.
    ms_data-t_items = temp1.
  ENDMETHOD.

  METHOD shown.
    result = count( val = pdf->page( page )->content( )
                    sub = |{ pdf->font( `Helvetica` )->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD new_form_defaults.
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ms_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = ms_form-orientation ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ms_form-margin_left ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ms_form-margin_bottom ).
    cl_abap_unit_assert=>assert_initial( ms_form-t_element ).
  ENDMETHOD.

  METHOD resolve_components.
    cl_abap_unit_assert=>assert_equals(
        exp = `Dear Ada, order 4711 to Bonn.`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `Dear {NAME}, order {number} to {HEAD-CITY}.`
                                              data = ms_data ) ).
    " a dot separates like a hyphen, blanks around the name do not count
    cl_abap_unit_assert=>assert_equals(
        exp = `Bonn/Ada`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{head.city}/{ name }`
                                              data = ms_data ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `no placeholder`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `no placeholder`
                                              data = ms_data ) ).
  ENDMETHOD.

  METHOD resolve_unknown_stays.
    " a name the data does not have, a table, a structure, a path through
    " a value, an open brace: all stay as they are written
    cl_abap_unit_assert=>assert_equals(
        exp = `{NONE} {T_ITEMS} {HEAD} {NAME-X} {} {NAME`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NONE} {T_ITEMS} {HEAD} {NAME-X} {} {NAME`
                                              data = ms_data ) ).
    " the data is no structure at all
    cl_abap_unit_assert=>assert_equals(
        exp = `{NAME}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NAME}`
                                              data = `text` ) ).
  ENDMETHOD.

  METHOD resolve_formats.

    TYPES ty_p1 TYPE p LENGTH 16 DECIMALS 1.
    TYPES ty_p2 TYPE p LENGTH 16 DECIMALS 2.
    TYPES:
      BEGIN OF ty_s_order,
        bstdk TYPE d,
        uzeit TYPE t,
        netwr TYPE p LENGTH 8 DECIMALS 2,
        waers TYPE c LENGTH 5,
        menge TYPE p LENGTH 8 DECIMALS 3,
        meins TYPE c LENGTH 3,
        rate  TYPE p LENGTH 8 DECIMALS 3,
        datum TYPE string,
      END OF ty_s_order.
    DATA ls_order TYPE ty_s_order.
    DATA temp3 TYPE d.
    DATA temp4 TYPE ty_p2.
    DATA temp5 TYPE ty_p2.
    DATA temp6 TYPE ty_p1.
    DATA temp7 TYPE ty_p1.

    ls_order-bstdk = '20261128'.
    ls_order-uzeit = '134501'.
    ls_order-netwr = '1234.50'.
    ls_order-waers = `EUR`.
    ls_order-menge = '12.500'.
    ls_order-meins = `Q#9`.
    ls_order-rate = '0.125'.
    ls_order-datum = `20261231`.

    cl_abap_unit_assert=>assert_equals(
        exp = |{ ls_order-bstdk DATE = USER } { ls_order-uzeit TIME = USER }|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{BSTDK:date} {uzeit:TIME}`
                                              data = ls_order ) ).
    " a date in a text field is a date all the same
    temp3 = '20261231'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp3 DATE = USER }|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{DATUM:date}`
                                              data = ls_order ) ).
    " the currency from a component or as it is written
    temp4 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp4 NUMBER = USER } EUR|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NETWR:amount:WAERS}`
                                              data = ls_order ) ).
    temp5 = '1234.50'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp5 NUMBER = USER } EUR|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NETWR:amount:EUR}`
                                              data = ls_order ) ).
    temp6 = '12.5'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp6 NUMBER = USER } Q#9|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{MENGE:quantity:MEINS}`
                                              data = ls_order ) ).
    temp7 = '0.1'.
    cl_abap_unit_assert=>assert_equals(
        exp = |{ temp7 NUMBER = USER }|
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{RATE:number:1}`
                                              data = ls_order ) ).

  ENDMETHOD.

  METHOD resolve_format_unknown.
    " a format this class does not know, decimals that are no number, a
    " date that is none: the placeholder stays as it is written
    cl_abap_unit_assert=>assert_equals(
        exp = `{NAME:upper} {NUMBER:number:x} {NAME:date} {NONE:date}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NAME:upper} {NUMBER:number:x} {NAME:date} {NONE:date}`
                                              data = ms_data ) ).
  ENDMETHOD.

  METHOD check_consistent_form.
    DATA temp8 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp1 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp2 LIKE LINE OF temp1.
    ms_form-header = `{NAME} {page} of {PAGES}`.
    ms_form-footer = `{HEAD-CITY}`.
    CLEAR temp8.
    CLEAR temp9.
    temp9-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp9-text = `{NAME} {number:number:0} {HEAD.CITY}`.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp9-source = `t_items`.
    CLEAR temp1.
    temp2-name = `POS`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `text`.
    INSERT temp2 INTO TABLE temp1.
    temp9-t_column = temp1.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp9-source = `LOGO`.
    INSERT temp9 INTO TABLE temp8.
    CLEAR temp9.
    temp9-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp9-image = image_rgb( ).
    INSERT temp9 INTO TABLE temp8.
    ms_form-t_element = temp8.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                       data = ms_data ) ).
    " a table without rows has its columns all the same
    CLEAR ms_data-t_items.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                       data = ms_data ) ).
  ENDMETHOD.

  METHOD check_reports_unknown.

    DATA lt_exp TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp10 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp3 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp12 TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp14 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp15 LIKE LINE OF temp14.
    DATA temp16 TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp17 LIKE LINE OF temp16.
    DATA temp18 TYPE REF TO lcl_data.

    ms_form-header = `{NONE} {page}`.
    ms_form-footer = `{page}`.
    CLEAR temp10.
    CLEAR temp11.
    temp11-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp11-name = `greeting`.
    temp11-text = `{NAME} {NAMEX} {NAME:upper}`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp11-name = `items`.
    temp11-source = `T_ITEMS`.
    CLEAR temp3.
    temp4-name = `POS`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PRICE`.
    INSERT temp4 INTO TABLE temp3.
    temp11-t_column = temp3.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp11-name = `no rows`.
    temp11-source = `NAME`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp11-name = `logo`.
    temp11-source = `PICTURE`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp11-text = `{page}`.
    INSERT temp11 INTO TABLE temp10.
    ms_form-t_element = temp10.

    CLEAR temp12.
    CLEAR temp13.
    temp13-name = `NONE`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-header.
    temp13-element = 0.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAMEX`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp13-element = 1.
    temp13-label = `greeting`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAME:upper`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp13-element = 1.
    temp13-label = `greeting`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `PRICE`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-column.
    temp13-element = 2.
    temp13-label = `items`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `NAME`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-source.
    temp13-element = 3.
    temp13-label = `no rows`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `PICTURE`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-source.
    temp13-element = 4.
    temp13-label = `logo`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-name = `page`.
    temp13-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp13-element = 5.
    INSERT temp13 INTO TABLE temp12.
    lt_exp = temp12.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).

    " an object as the data: what it keeps to itself is unknown to a form
    ms_form-header = ``.
    ms_form-footer = ``.
    CLEAR temp14.
    temp15-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp15-text = `{SHOWN} {HIDDEN}`.
    INSERT temp15 INTO TABLE temp14.
    ms_form-t_element = temp14.
    CLEAR temp16.
    temp17-name = `HIDDEN`.
    temp17-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp17-element = 1.
    INSERT temp17 INTO TABLE temp16.
    lt_exp = temp16.
    CREATE OBJECT temp18 TYPE lcl_data.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                            data = temp18 ) ).

  ENDMETHOD.

  METHOD resolve_without_data.
    cl_abap_unit_assert=>assert_equals( exp = `Dear {NAME}`
                                        act = zabaputil_cl_util_pdf_form=>resolve( `Dear {NAME}` ) ).
  ENDMETHOD.

  METHOD empty_form_one_page.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD page_format.
    DATA lo_page TYPE REF TO zabaputil_cl_util_pdf_page.
    ms_form-format = `A5`.
    ms_form-orientation = `L`.
    lo_page = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = zabaputil_cl_util_pdf_writer=>num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `419.53` act = zabaputil_cl_util_pdf_writer=>num( lo_page->height_pt( ) ) ).

    " a form that names no format is A4 portrait
    CLEAR ms_form-format.
    CLEAR ms_form-orientation.
    lo_page = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = zabaputil_cl_util_pdf_writer=>num( lo_page->width_pt( ) ) ).
  ENDMETHOD.

  METHOD flow_text.
    DATA temp19 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp20 LIKE LINE OF temp19.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp19.
    temp20-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp20-text = `Hi`.
    temp20-font = `Courier`.
    temp20-size = 12.
    temp20-color = `FF0000`.
    INSERT temp20 INTO TABLE temp19.
    ms_form-t_element = temp19.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    " 20 mm are 56.693 points; the line is 15 high, the baseline of
    " Courier at 12 points 10.332 below its top
    cl_abap_unit_assert=>assert_equals( exp = `q 1 0 0 rg BT /F2 12 Tf 56.693 774.865 Td <4869> Tj ET Q`
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD flow_text_placeholders.
    DATA temp21 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp22 LIKE LINE OF temp21.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp21.
    temp22-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp22-text = `Dear {NAME}`.
    INSERT temp22 INTO TABLE temp21.
    ms_form-t_element = temp21.
    " with data the component is printed, without it the placeholder
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Dear Ada` ) ).
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Dear {NAME}` ) ).
  ENDMETHOD.

  METHOD flow_space_and_break.
    DATA temp23 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp24 LIKE LINE OF temp23.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    CLEAR temp23.
    temp24-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp24-text = `a`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp24-text = ``.
    temp24-h = 30.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp24-text = `b`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    temp24-text = ``.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    temp24-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp24-text = `c`.
    temp24-h = 0.
    INSERT temp24 INTO TABLE temp23.
    ms_form-t_element = temp23.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    " a starts at 20 mm, its baseline 8.805 points below the top of its
    " line; b one line (12.5 points) and 30 mm (85.039) further down
    lv_content = lo_pdf->page( 1 )->content( ).
    temp1 = boolc( lv_content CS `BT /F1 10 Tf 56.693 776.392 Td <61> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( lv_content CS `BT /F1 10 Tf 56.693 678.853 Td <62> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    cl_abap_unit_assert=>assert_equals( exp = `BT /F1 10 Tf 56.693 776.392 Td <63> Tj ET`
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD flow_rule.
    DATA temp25 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp26 LIKE LINE OF temp25.
    DATA lv_content TYPE string.
    DATA temp3 TYPE xsdboolean.
    CLEAR temp25.
    temp26-type = zabaputil_cl_util_pdf_form=>cs_type-line.
    INSERT temp26 INTO TABLE temp25.
    ms_form-t_element = temp25.
    lv_content = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ).
    " from margin to margin
    temp3 = boolc( lv_content CS `56.693 778.947 m 538.587 778.947 l S` ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD flow_table_rows.
    DATA temp27 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp5 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp6 LIKE LINE OF temp5.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp4 TYPE xsdboolean.
    CLEAR temp27.
    temp28-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp28-source = `t_items`.
    CLEAR temp5.
    temp6-name = `pos`.
    temp6-title = `Pos`.
    temp6-width = 20.
    temp6-align = `R`.
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `text`.
    temp6-title = `Item`.
    temp6-width = 0.
    temp6-align = `L`.
    INSERT temp6 INTO TABLE temp5.
    temp28-t_column = temp5.
    INSERT temp28 INTO TABLE temp27.
    ms_form-t_element = temp27.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Nut` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `20` ) ).
    " the header row is in the bold cut of the font
    lv_content = lo_pdf->page( 1 )->content( ).
    temp4 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Item` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp4 ).
    " header, two rows, two columns
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD flow_table_sample_rows.
    DATA temp29 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp30 LIKE LINE OF temp29.
    DATA temp7 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp8 LIKE LINE OF temp7.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ms_form-t_element.
    DATA temp32 LIKE sy-tabix.
    FIELD-SYMBOLS <temp33> LIKE LINE OF ms_form-t_element.
    DATA temp34 LIKE sy-tabix.
    CLEAR temp29.
    temp30-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp30-source = `t_items`.
    CLEAR temp7.
    temp8-name = `pos`.
    temp8-title = `Pos`.
    temp8-width = 20.
    temp8-align = `R`.
    INSERT temp8 INTO TABLE temp7.
    temp8-name = `text`.
    temp8-title = `Item`.
    temp8-width = 0.
    temp8-align = `L`.
    INSERT temp8 INTO TABLE temp7.
    temp30-t_column = temp7.
    INSERT temp30 INTO TABLE temp29.
    ms_form-t_element = temp29.
    " printed without data: three rows that name the components
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{TEXT}` ) ).
    " and with data that has no such table
    temp32 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp31>-source = `none`.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
    " a component that is no table
    temp34 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp33>-source = `name`.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `{POS}` ) ).
  ENDMETHOD.

  METHOD flow_table_no_columns.
    DATA temp35 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp36 LIKE LINE OF temp35.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp35.
    temp36-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp36-source = `t_items`.
    INSERT temp36 INTO TABLE temp35.
    ms_form-t_element = temp35.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_position.
    " y is the top of the line: the baseline of Helvetica at 10 points is
    " 7.18 points below it. 10 mm from the left, 30 mm from the top
    DATA temp37 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp38 LIKE LINE OF temp37.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp37.
    temp38-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp38-fixed = abap_true.
    temp38-x = 10.
    temp38-y = 30.
    temp38-text = `No. {NUMBER}`.
    INSERT temp38 INTO TABLE temp37.
    ms_form-t_element = temp37.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD fixed_text_wraps.
    " 20 mm are 56.693 points: `aaaa bbbb` in Courier at 10 points is 54
    " wide and fits, the third word does not. Right aligned in the box
    DATA temp39 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp40 LIKE LINE OF temp39.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    CLEAR temp39.
    temp40-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp40-fixed = abap_true.
    temp40-x = 10.
    temp40-y = 30.
    temp40-w = 20.
    temp40-font = `Courier`.
    temp40-align = `R`.
    temp40-text = |aaaa bbbb cccc\nd|.
    INSERT temp40 INTO TABLE temp39.
    ms_form-t_element = temp39.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
    " the box ends at 30 mm = 85.039 points; the lines are 12.5 points apart
    temp5 = boolc( lv_content CS `BT /F2 10 Tf 31.039 750.561 Td <616161612062626262> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    temp6 = boolc( lv_content CS `BT /F2 10 Tf 61.039 738.061 Td <63636363> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    temp7 = boolc( lv_content CS `BT /F2 10 Tf 79.039 725.561 Td <64> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD fixed_first_or_every.
    DATA temp41 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp42 LIKE LINE OF temp41.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp41.
    temp42-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    temp42-fixed = abap_false.
    temp42-every_page = abap_false.
    temp42-text = ``.
    INSERT temp42 INTO TABLE temp41.
    temp42-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp42-fixed = abap_true.
    temp42-every_page = abap_false.
    temp42-text = `first`.
    INSERT temp42 INTO TABLE temp41.
    temp42-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp42-fixed = abap_true.
    temp42-every_page = abap_true.
    temp42-text = `every`.
    INSERT temp42 INTO TABLE temp41.
    ms_form-t_element = temp41.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `first` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `every` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `every` ) ).
  ENDMETHOD.

  METHOD fixed_line_and_rect.
    " in points: 10 mm = 28.346, 20 mm = 56.693, 100 mm = 283.465
    DATA temp43 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp44 LIKE LINE OF temp43.
    DATA lv_content TYPE string.
    CLEAR temp43.
    temp44-type = zabaputil_cl_util_pdf_form=>cs_type-line.
    temp44-fixed = abap_true.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 0.
    temp44-size = 2.
    temp44-color = `FF0000`.
    temp44-fill = ``.
    INSERT temp44 INTO TABLE temp43.
    temp44-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp44-fixed = abap_false.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 20.
    temp44-size = 0.
    temp44-color = ``.
    temp44-fill = ``.
    INSERT temp44 INTO TABLE temp43.
    temp44-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp44-fixed = abap_true.
    temp44-x = 10.
    temp44-y = 10.
    temp44-w = 100.
    temp44-h = 20.
    temp44-size = 0.
    temp44-color = ``.
    temp44-fill = `0000FF`.
    INSERT temp44 INTO TABLE temp43.
    ms_form-t_element = temp43.
    lv_content = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals(
        exp = |1 0 0 RG\n2 w\n28.346 813.544 m 311.811 813.544 l S\n| &&
              |0 0 0 RG\n0.5 w\n28.346 756.851 283.465 56.693 re S\n| &&
              |0 0 0 RG\n0.5 w\n0 0 1 rg\n28.346 756.851 283.465 56.693 re B|
        act = lv_content ).
  ENDMETHOD.

  METHOD image_of_the_form.
    " fixed: 40 mm wide, the height follows from 2 x 2 pixels. In the
    " flow: at the left margin, and the text after it starts below it
    DATA temp45 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp46 LIKE LINE OF temp45.
    DATA lv_content TYPE string.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp47 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp48 LIKE LINE OF temp47.
    CLEAR temp45.
    temp46-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp46-fixed = abap_true.
    temp46-x = 10.
    temp46-y = 10.
    temp46-w = 40.
    temp46-text = ``.
    temp46-image = image_rgb( ).
    INSERT temp46 INTO TABLE temp45.
    temp46-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp46-fixed = abap_false.
    temp46-x = 0.
    temp46-y = 0.
    temp46-w = 10.
    temp46-text = ``.
    temp46-image = image_rgb( ).
    INSERT temp46 INTO TABLE temp45.
    temp46-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp46-fixed = abap_false.
    temp46-x = 0.
    temp46-y = 0.
    temp46-w = 0.
    temp46-text = `a`.
    temp46-image = ``.
    INSERT temp46 INTO TABLE temp45.
    ms_form-t_element = temp45.
    lv_content = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ).
    " the flow is written first, so its image is the first one of the file;
    " 10 mm of image move the text below it down by 28.346 points
    temp8 = boolc( lv_content CS `q 28.346 0 0 28.346 56.693 756.851 cm /I1 Do Q` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_content CS `BT /F1 10 Tf 56.693 748.046 Td <61> Tj ET` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lv_content CS `q 113.386 0 0 113.386 28.346 700.158 cm /I2 Do Q` ).
    cl_abap_unit_assert=>assert_true( temp10 ).

    " an element without an image prints nothing
    CLEAR temp47.
    temp48-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp48-fixed = abap_true.
    INSERT temp48 INTO TABLE temp47.
    ms_form-t_element = temp47.
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD image_from_data.
    DATA temp49 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp50 LIKE LINE OF temp49.
    DATA lv_content TYPE string.
    ms_data-logo = image_rgb( ).
    CLEAR temp49.
    temp50-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp50-fixed = abap_true.
    temp50-x = 10.
    temp50-y = 10.
    temp50-w = 40.
    temp50-source = `logo`.
    INSERT temp50 INTO TABLE temp49.
    ms_form-t_element = temp49.
    lv_content = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                     data = ms_data )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = `q 113.386 0 0 113.386 28.346 700.158 cm /I1 Do Q`
                                        act = lv_content ).
    " without data there is nothing to show
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD header_and_footer.
    DATA temp51 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp52 LIKE LINE OF temp51.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    ms_form-header = `Order {NUMBER}`.
    ms_form-footer = `{page}/{pages}`.
    CLEAR temp51.
    temp52-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp52 INTO TABLE temp51.
    ms_form-t_element = temp51.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `Order 4711` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `1/2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 2
                                                     text = `2/2` ) ).
  ENDMETHOD.

  METHOD title_of_the_document.
    DATA lv_hex TYPE string.
    DATA temp11 TYPE xsdboolean.
    ms_form-title = `Ti`.
    lv_hex = zabaputil_cl_util_pdf_form=>render( ms_form ).
    temp11 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Title <FEFF00540069>` ) ).
    cl_abap_unit_assert=>assert_true( temp11 ).
  ENDMETHOD.

  METHOD render_file.
    DATA temp53 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp54 LIKE LINE OF temp53.
    DATA lv_hex TYPE string.
    DATA temp12 TYPE xsdboolean.
    CLEAR temp53.
    temp54-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp54-text = `Dear {NAME}`.
    INSERT temp54 INTO TABLE temp53.
    ms_form-t_element = temp53.
    lv_hex = zabaputil_cl_util_pdf_form=>render( val  = ms_form
                                            data = ms_data ).
    " %PDF-1.4 at the start, %%EOF and a line feed at the end
    cl_abap_unit_assert=>assert_equals( exp = `255044462D312E34`
                                        act = substring( val = lv_hex
                                                         len = 16 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2525454F460A`
                                        act = substring( val = lv_hex
                                                         off = strlen( lv_hex ) - 12 ) ).
    temp12 = boolc( xstrlen( zabaputil_cl_util_pdf_form=>render( ms_form ) ) > 300 ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

  METHOD unknown_type_is_skipped.
    DATA temp55 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp56 LIKE LINE OF temp55.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp55.
    temp56-type = `CHART`.
    temp56-fixed = abap_false.
    temp56-text = `x`.
    INSERT temp56 INTO TABLE temp55.
    temp56-type = `CHART`.
    temp56-fixed = abap_true.
    temp56-text = `x`.
    INSERT temp56 INTO TABLE temp55.
    temp56-type = ``.
    temp56-fixed = abap_false.
    temp56-text = `x`.
    INSERT temp56 INTO TABLE temp55.
    ms_form-t_element = temp55.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD object_public_attributes.
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    cl_abap_unit_assert=>assert_equals(
        exp = `visible in Bonn`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{SHOWN} in {head-city}`
                                              data = lo_data ) ).
    " private, static, a constant, a method name, nothing at all: no part
    " of what the object hands to a form
    cl_abap_unit_assert=>assert_equals(
        exp = `{HIDDEN} {GV_STATIC} {C_FIXED} {CONSTRUCTOR} {NONE}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{HIDDEN} {GV_STATIC} {C_FIXED} {CONSTRUCTOR} {NONE}`
                                              data = lo_data ) ).
    " a table and an object are no text
    cl_abap_unit_assert=>assert_equals(
        exp = `{T_ROWS} {OTHER}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{T_ROWS} {OTHER}`
                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD object_through_reference.
    " an attribute that is an object is a level of the path like a structure
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    CREATE OBJECT lo_data->other TYPE lcl_data.
    lo_data->other->shown = `inner`.
    cl_abap_unit_assert=>assert_equals(
        exp = `inner Bonn`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{OTHER-SHOWN} {OTHER-HEAD-CITY}`
                                              data = lo_data ) ).
    " an initial reference leads nowhere
    CLEAR lo_data->other.
    cl_abap_unit_assert=>assert_equals(
        exp = `{OTHER-SHOWN}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{OTHER-SHOWN}`
                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD object_table_rows.
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA temp57 TYPE zabaputil_cl_util_pdf_demo=>ty_t_item.
    DATA temp58 LIKE LINE OF temp57.
    DATA temp59 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp60 LIKE LINE OF temp59.
    DATA temp9 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp10 LIKE LINE OF temp9.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CREATE OBJECT lo_demo TYPE zabaputil_cl_util_pdf_demo.
    lo_demo->vbeln = `80004711`.
    lo_demo->address-city = `Bonn`.
    CLEAR temp57.
    temp58-posnr = 10.
    temp58-arktx = `Hex nut M8`.
    INSERT temp58 INTO TABLE temp57.
    temp58-posnr = 20.
    temp58-arktx = `Hex bolt M8 x 40`.
    INSERT temp58 INTO TABLE temp57.
    temp58-posnr = 30.
    temp58-arktx = `Washer 8.4 mm`.
    INSERT temp58 INTO TABLE temp57.
    temp58-posnr = 40.
    temp58-arktx = `Thread locking fluid`.
    INSERT temp58 INTO TABLE temp57.
    lo_demo->t_items = temp57.
    CLEAR temp59.
    CLEAR temp60.
    temp60-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp60-text = `Delivery {VBELN} to {ADDRESS-CITY}`.
    INSERT temp60 INTO TABLE temp59.
    CLEAR temp60.
    temp60-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp60-source = `t_items`.
    CLEAR temp9.
    temp10-name = `posnr`.
    temp10-title = `Item`.
    temp10-width = 20.
    temp10-align = `R`.
    INSERT temp10 INTO TABLE temp9.
    temp10-name = `arktx`.
    temp10-title = `Material`.
    temp10-width = 0.
    temp10-align = `L`.
    INSERT temp10 INTO TABLE temp9.
    temp60-t_column = temp9.
    INSERT temp60 INTO TABLE temp59.
    ms_form-t_element = temp59.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Delivery 80004711 to Bonn` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Washer 8.4 mm` ) ).
    " the text, a header row and four rows of two cells
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = count( val = lo_pdf->page( 1 )->content( )
                                                     sub = ` Tj` ) ).
  ENDMETHOD.

  METHOD fields_of_a_structure.
    DATA lt_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp61 TYPE zabaputil_cl_util_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_field.
    DATA temp12 LIKE sy-tabix.
    DATA temp62 TYPE zabaputil_cl_util_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_field.
    DATA temp14 LIKE sy-tabix.
    DATA temp63 TYPE zabaputil_cl_util_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_field.
    DATA temp16 LIKE sy-tabix.
    DATA temp64 TYPE zabaputil_cl_util_pdf_form=>ty_s_field.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_field.
    DATA temp18 LIKE sy-tabix.
    lt_field = zabaputil_cl_util_pdf_form=>fields( ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 7 act = lines( lt_field ) ).
    CLEAR temp61.
    temp61-path = `NAME`.
    temp61-kind = `VALUE`.
    temp12 = sy-tabix.
    READ TABLE lt_field INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp61
        act = <temp11> ).
    " a structure is a level of the path, not a field of its own
    CLEAR temp62.
    temp62-path = `HEAD-CITY`.
    temp62-kind = `VALUE`.
    temp14 = sy-tabix.
    READ TABLE lt_field INDEX 3 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp62
        act = <temp13> ).
    " a table, then one row per component of its rows
    CLEAR temp63.
    temp63-path = `T_ITEMS`.
    temp63-kind = `TABLE`.
    temp16 = sy-tabix.
    READ TABLE lt_field INDEX 4 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp63
        act = <temp15> ).
    CLEAR temp64.
    temp64-path = `TEXT`.
    temp64-kind = `COLUMN`.
    temp64-parent = `T_ITEMS`.
    temp18 = sy-tabix.
    READ TABLE lt_field INDEX 6 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp64
        act = <temp17> ).
    " a text has no fields
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>fields( `text` ) ).
  ENDMETHOD.

  METHOD fields_of_an_object.
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA lt_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp13 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    DATA temp14 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    DATA temp15 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    DATA temp16 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    DATA lt_local TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp19 TYPE REF TO lcl_data.
    DATA temp17 TYPE xsdboolean.
    DATA temp5 LIKE sy-subrc.
    DATA temp18 TYPE xsdboolean.
    DATA temp6 LIKE sy-subrc.
    DATA temp20 TYPE xsdboolean.
    DATA temp7 LIKE sy-subrc.
    DATA temp21 TYPE xsdboolean.
    DATA temp8 LIKE sy-subrc.
    DATA temp22 TYPE xsdboolean.
    DATA temp9 LIKE sy-subrc.
    DATA temp23 TYPE xsdboolean.
    DATA temp10 LIKE sy-subrc.
    CREATE OBJECT lo_demo TYPE zabaputil_cl_util_pdf_demo.
    lt_field = zabaputil_cl_util_pdf_form=>fields( lo_demo ).
    READ TABLE lt_field WITH KEY path = `VBELN` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp13 = boolc( temp1 = 0 ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    READ TABLE lt_field WITH KEY path = `ADDRESS-CITY` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp14 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    READ TABLE lt_field WITH KEY path = `T_ITEMS` kind = `TABLE` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp15 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    READ TABLE lt_field WITH KEY path = `MATNR` kind = `COLUMN` parent = `T_ITEMS` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp16 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_true(
        temp16 ).
    " four values, three of the address, the table and its five columns
    cl_abap_unit_assert=>assert_equals( exp = 13 act = lines( lt_field ) ).

    " only what is public: no private attribute, no constant, no static
    CREATE OBJECT temp19 TYPE lcl_data.
    lt_local = zabaputil_cl_util_pdf_form=>fields( temp19 ).
    READ TABLE lt_local WITH KEY path = `SHOWN` TRANSPORTING NO FIELDS.
    temp5 = sy-subrc.
    temp17 = boolc( temp5 = 0 ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    READ TABLE lt_local WITH KEY path = `HIDDEN` TRANSPORTING NO FIELDS.
    temp6 = sy-subrc.
    temp18 = boolc( temp6 = 0 ).
    cl_abap_unit_assert=>assert_false( temp18 ).
    READ TABLE lt_local WITH KEY path = `C_FIXED` TRANSPORTING NO FIELDS.
    temp7 = sy-subrc.
    temp20 = boolc( temp7 = 0 ).
    cl_abap_unit_assert=>assert_false( temp20 ).
    READ TABLE lt_local WITH KEY path = `GV_STATIC` TRANSPORTING NO FIELDS.
    temp8 = sy-subrc.
    temp21 = boolc( temp8 = 0 ).
    cl_abap_unit_assert=>assert_false( temp21 ).
    " rows that are no structure: a table without columns
    READ TABLE lt_local WITH KEY path = `T_ROWS` kind = `TABLE` TRANSPORTING NO FIELDS.
    temp9 = sy-subrc.
    temp22 = boolc( temp9 = 0 ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    READ TABLE lt_local WITH KEY parent = `T_ROWS` TRANSPORTING NO FIELDS.
    temp10 = sy-subrc.
    temp23 = boolc( temp10 = 0 ).
    cl_abap_unit_assert=>assert_false( temp23 ).
  ENDMETHOD.

  METHOD fields_stop_at_a_cycle.
    " an object that points at itself is followed three levels deep
    DATA lo_data TYPE REF TO lcl_data.
    DATA lt_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp24 TYPE xsdboolean.
    DATA temp11 LIKE sy-subrc.
    DATA temp25 TYPE xsdboolean.
    DATA temp12 LIKE sy-subrc.
    CREATE OBJECT lo_data TYPE lcl_data.
    lo_data->other = lo_data.
    lt_field = zabaputil_cl_util_pdf_form=>fields( lo_data ).
    READ TABLE lt_field WITH KEY path = `OTHER-OTHER-SHOWN` TRANSPORTING NO FIELDS.
    temp11 = sy-subrc.
    temp24 = boolc( temp11 = 0 ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    READ TABLE lt_field WITH KEY path = `OTHER-OTHER-OTHER-SHOWN` TRANSPORTING NO FIELDS.
    temp12 = sy-subrc.
    temp25 = boolc( temp12 = 0 ).
    cl_abap_unit_assert=>assert_false( temp25 ).
  ENDMETHOD.

  METHOD data_sample_of_a_class.
    " the name from a reference typed with the class: in a renamed copy of
    " this repository it is the renamed class
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA li_data TYPE REF TO zabaputil_if_util_pdf_data.
    FIELD-SYMBOLS <temp65> LIKE LINE OF lo_demo->t_items.
    DATA temp66 LIKE sy-tabix.
    FIELD-SYMBOLS <temp67> LIKE LINE OF lo_demo->t_items.
    DATA temp68 LIKE sy-tabix.
    FIELD-SYMBOLS <temp69> LIKE LINE OF lo_demo->t_items.
    DATA temp70 LIKE sy-tabix.
    li_data = zabaputil_cl_util_pdf_form=>data_sample( zabaputil_cl_util_pdf_context=>rtti_get_ref_type_name( lo_demo ) ).
    cl_abap_unit_assert=>assert_bound( li_data ).
    " the class sets nothing: a text shows its name, a table has three rows
    cl_abap_unit_assert=>assert_equals( exp = `NAME in CITY`
                                        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{NAME} in {ADDRESS-CITY}`
                                                                              data = li_data ) ).
    lo_demo ?= li_data.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lo_demo->t_items ) ).
    temp66 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp65>.
    sy-tabix = temp66.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 20 act = <temp65>-posnr ).
    temp68 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 2 ASSIGNING <temp67>.
    sy-tabix = temp68.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MATNR 2` act = <temp67>-matnr ).
    temp70 = sy-tabix.
    READ TABLE lo_demo->t_items INDEX 3 ASSIGNING <temp69>.
    sy-tabix = temp70.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `37.50` act = |{ <temp69>-lfimg }| ).
  ENDMETHOD.

  METHOD data_sample_refused.
    " a class that is no data class, a name that is no class, no name
    DATA lt_name TYPE string_table.
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    DATA li_data   TYPE REF TO zabaputil_if_util_pdf_data.
    DATA temp71 TYPE string_table.
    DATA lv_name LIKE LINE OF lt_name.
    CLEAR temp71.
    INSERT zabaputil_cl_util_pdf_context=>rtti_get_ref_type_name( lo_writer ) INTO TABLE temp71.
    INSERT zabaputil_cl_util_pdf_context=>rtti_get_ref_type_name( li_data ) INTO TABLE temp71.
    INSERT `ZABAPUTIL_NO_SUCH_CLASS` INTO TABLE temp71.
    INSERT `` INTO TABLE temp71.
    lt_name = temp71.
    LOOP AT lt_name INTO lv_name.
      TRY.
          zabaputil_cl_util_pdf_form=>data_sample( lv_name ).
          cl_abap_unit_assert=>fail( lv_name ).
        CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD form_with_its_data_class.
    " what an editor does for its preview: the form names its class
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA temp73 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp74 LIKE LINE OF temp73.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    ms_form-data_class = zabaputil_cl_util_pdf_context=>rtti_get_ref_type_name( lo_demo ).
    CLEAR temp73.
    temp74-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp74-text = `Order {BSTNK}`.
    INSERT temp74 INTO TABLE temp73.
    ms_form-t_element = temp73.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = zabaputil_cl_util_pdf_form=>data_sample( ms_form-data_class ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Order BSTNK` ) ).
  ENDMETHOD.

  METHOD items.
      DATA temp75 TYPE ltcl_form=>ty_s_item.
    CLEAR ms_data-t_items.
    DO val TIMES.
      CLEAR temp75.
      temp75-pos = sy-index.
      temp75-text = `Nut`.
      INSERT temp75 INTO TABLE ms_data-t_items.
    ENDDO.
  ENDMETHOD.

  METHOD absolute_text_position.
    DATA temp76 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp77 LIKE LINE OF temp76.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    " an element of an absolute form stands at its position without being
    " marked as fixed - the same line fixed_text_position expects
    ms_form-absolute = abap_true.
    CLEAR temp76.
    temp77-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp77-x = 10.
    temp77-y = 30.
    temp77-text = `No. {NUMBER}`.
    INSERT temp77 INTO TABLE temp76.
    ms_form-t_element = temp76.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `No. 4711` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_has_no_flow.
    DATA temp78 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp79 LIKE LINE OF temp78.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    " a space and a page break mean nothing on a canvas
    ms_form-absolute = abap_true.
    CLEAR temp78.
    CLEAR temp79.
    temp79-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp79-h = 50.
    INSERT temp79 INTO TABLE temp78.
    CLEAR temp79.
    temp79-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp79 INTO TABLE temp78.
    CLEAR temp79.
    temp79-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp79-x = 10.
    temp79-y = 30.
    temp79-text = `Here`.
    INSERT temp79 INTO TABLE temp78.
    ms_form-t_element = temp78.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 28.346 749.671 Td { lo_pdf->font( `Helvetica` )->encode( `Here` ) } Tj ET|
        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_table_position.
    " a table 30 mm from the left and 100 mm from the top is the table of
    " a flow that has this left margin and 80 mm of space above it
    DATA temp80 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp81 LIKE LINE OF temp80.
    DATA lt_column LIKE temp80.
    DATA ls_flow LIKE ms_form.
    DATA temp82 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp83 LIKE LINE OF temp82.
    DATA lo_flow TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp84 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp85 LIKE LINE OF temp84.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    FIELD-SYMBOLS <temp86> LIKE LINE OF ms_form-t_element.
    DATA temp87 LIKE sy-tabix.
    DATA lv_content TYPE string.
    DATA temp26 TYPE xsdboolean.
    DATA temp27 TYPE xsdboolean.
    CLEAR temp80.
    temp81-name = `pos`.
    temp81-title = `Pos`.
    temp81-width = 20.
    temp81-align = `R`.
    INSERT temp81 INTO TABLE temp80.
    temp81-name = `text`.
    temp81-title = `Item`.
    temp81-width = 0.
    temp81-align = `L`.
    INSERT temp81 INTO TABLE temp80.
    lt_column = temp80.

    ls_flow = ms_form.
    ls_flow-margin_left = 30.
    CLEAR temp82.
    CLEAR temp83.
    temp83-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp83-h = 80.
    INSERT temp83 INTO TABLE temp82.
    CLEAR temp83.
    temp83-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp83-source = `t_items`.
    temp83-t_column = lt_column.
    INSERT temp83 INTO TABLE temp82.
    ls_flow-t_element = temp82.
    lo_flow = zabaputil_cl_util_pdf_form=>build( val  = ls_flow
                                                  data = ms_data ).

    " without a width it ends at the right margin of the form
    ms_form-absolute = abap_true.
    CLEAR temp84.
    temp85-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp85-x = 30.
    temp85-y = 100.
    temp85-h = 20.
    temp85-source = `t_items`.
    temp85-t_column = lt_column.
    INSERT temp85 INTO TABLE temp84.
    ms_form-t_element = temp84.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = lo_flow->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " 100 mm wide: 20 mm for the first column, 80 mm (226.772 points) for
    " the second, which starts 50 mm (141.732 points) from the left. The
    " header row is 18.5 points high, its top edge 100 mm from the top
    temp87 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp86>.
    sy-tabix = temp87.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp86>-w = 100.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp26 = boolc( lv_content CS `85.039 539.925 56.693 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp26 ).
    temp27 = boolc( lv_content CS `141.732 539.925 226.772 18.5 re B` ).
    cl_abap_unit_assert=>assert_true( temp27 ).
  ENDMETHOD.

  METHOD absolute_below_a_table.
    " what stands below a table keeps its distance to the end of the
    " table, however high the table was drawn on the canvas; what stands
    " beside it stays where it is
    DATA temp88 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp89 LIKE LINE OF temp88.
    DATA lt_column LIKE temp88.
    DATA temp90 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp91 LIKE LINE OF temp90.
    DATA lo_low TYPE REF TO zabaputil_cl_util_pdf.
    FIELD-SYMBOLS <temp92> LIKE LINE OF ms_form-t_element.
    DATA temp93 LIKE sy-tabix.
    FIELD-SYMBOLS <temp94> LIKE LINE OF ms_form-t_element.
    DATA temp95 LIKE sy-tabix.
    DATA lo_high TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp28 TYPE xsdboolean.
    DATA lo_empty TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp88.
    temp89-name = `pos`.
    temp89-title = `Pos`.
    temp89-width = 20.
    temp89-align = `R`.
    INSERT temp89 INTO TABLE temp88.
    temp89-name = `text`.
    temp89-title = `Item`.
    temp89-width = 0.
    temp89-align = `L`.
    INSERT temp89 INTO TABLE temp88.
    lt_column = temp88.

    ms_form-absolute = abap_true.
    CLEAR temp90.
    CLEAR temp91.
    temp91-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp91-x = 20.
    temp91-y = 115.
    temp91-text = `Below`.
    INSERT temp91 INTO TABLE temp90.
    CLEAR temp91.
    temp91-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp91-x = 150.
    temp91-y = 102.
    temp91-text = `Beside`.
    INSERT temp91 INTO TABLE temp90.
    CLEAR temp91.
    temp91-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp91-x = 20.
    temp91-y = 100.
    temp91-w = 100.
    temp91-h = 10.
    temp91-source = `t_items`.
    temp91-t_column = lt_column.
    INSERT temp91 INTO TABLE temp90.
    ms_form-t_element = temp90.
    lo_low = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).

    temp93 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp92>.
    sy-tabix = temp93.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp92>-y = 135.
    temp95 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp94>.
    sy-tabix = temp95.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp94>-h = 30.
    lo_high = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                  data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = lo_low->page( 1 )->content( )
                                        act = lo_high->page( 1 )->content( ) ).

    " Beside: 150 mm from the left, the top of the line 102 mm from the top
    temp28 = boolc( lo_low->page( 1 )->content( ) CS |425.197 545.576 Td { lo_low->font( `Helvetica` )->encode( `Beside` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp28 ).

    " without rows the table is its header row, and Below moves up with it
    CLEAR ms_data-t_items.
    lo_empty = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                   data = ms_data ).
    cl_abap_unit_assert=>assert_differs( exp = lo_high->page( 1 )->content( )
                                         act = lo_empty->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_empty
                                                     page = 1
                                                     text = `Below` ) ).
  ENDMETHOD.

  METHOD absolute_table_pages.
    DATA temp96 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp97 LIKE LINE OF temp96.
    DATA temp20 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp21 LIKE LINE OF temp20.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_last TYPE i.
    DATA temp29 TYPE xsdboolean.
    " a table that goes on on the next page takes what is below it along
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp96.
    CLEAR temp97.
    temp97-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp97-x = 20.
    temp97-y = 30.
    temp97-text = `Above`.
    INSERT temp97 INTO TABLE temp96.
    CLEAR temp97.
    temp97-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp97-x = 20.
    temp97-y = 115.
    temp97-text = `Below`.
    INSERT temp97 INTO TABLE temp96.
    CLEAR temp97.
    temp97-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp97-x = 20.
    temp97-y = 100.
    temp97-w = 100.
    temp97-h = 10.
    temp97-source = `t_items`.
    CLEAR temp20.
    temp21-name = `pos`.
    temp21-title = `Pos`.
    temp21-width = 20.
    temp21-align = `R`.
    INSERT temp21 INTO TABLE temp20.
    temp97-t_column = temp20.
    INSERT temp97 INTO TABLE temp96.
    ms_form-t_element = temp96.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_last = lo_pdf->page_count( ).
    temp29 = boolc( lv_last > 1 ).
    cl_abap_unit_assert=>assert_true( temp29 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf = lo_pdf page = 1 text = `Above` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = shown( pdf = lo_pdf page = 1 text = `Below` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf = lo_pdf page = lv_last text = `Below` ) ).
  ENDMETHOD.

  METHOD absolute_text_grows.
    DATA temp98 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp99 LIKE LINE OF temp98.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp100 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp101 LIKE LINE OF temp100.
    DATA lo_fixed TYPE REF TO zabaputil_cl_util_pdf.
    FIELD-SYMBOLS <temp102> LIKE LINE OF ms_form-t_element.
    DATA temp103 LIKE sy-tabix.
    FIELD-SYMBOLS <temp104> LIKE LINE OF ms_form-t_element.
    DATA temp105 LIKE sy-tabix.
    FIELD-SYMBOLS <temp106> LIKE LINE OF ls_fixed-t_element.
    DATA temp107 LIKE sy-tabix.
    " 14.4 points: a line is 6.35 mm high, four lines 25.4 mm. The text is
    " drawn 5 mm high: what stands below it keeps its distance to where
    " its lines end, what stands beside it stays where it is
    ms_form-absolute = abap_true.
    CLEAR temp98.
    CLEAR temp99.
    temp99-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp99-x = 20.
    temp99-y = 60.
    temp99-text = `Below`.
    INSERT temp99 INTO TABLE temp98.
    CLEAR temp99.
    temp99-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp99-x = 150.
    temp99-y = 52.
    temp99-text = `Beside`.
    INSERT temp99 INTO TABLE temp98.
    CLEAR temp99.
    temp99-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp99-x = 20.
    temp99-y = 50.
    temp99-h = 5.
    temp99-size = `14.4`.
    temp99-text = |A\nB\nC\nD|.
    INSERT temp99 INTO TABLE temp98.
    ms_form-t_element = temp98.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).

    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp100.
    CLEAR temp101.
    temp101-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp101-fixed = abap_true.
    temp101-x = 20.
    temp101-y = 50.
    temp101-size = `14.4`.
    temp101-text = |A\nB\nC\nD|.
    INSERT temp101 INTO TABLE temp100.
    CLEAR temp101.
    temp101-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp101-fixed = abap_true.
    temp101-x = 150.
    temp101-y = 52.
    temp101-text = `Beside`.
    INSERT temp101 INTO TABLE temp100.
    CLEAR temp101.
    temp101-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp101-fixed = abap_true.
    temp101-x = 20.
    temp101-y = `80.4`.
    temp101-text = `Below`.
    INSERT temp101 INTO TABLE temp100.
    ls_fixed-t_element = temp100.
    lo_fixed = zabaputil_cl_util_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    " drawn high enough, nothing moves
    temp103 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 3 ASSIGNING <temp102>.
    sy-tabix = temp103.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp102>-h = 30.
    temp105 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp104>.
    sy-tabix = temp105.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp104>-y = 85.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    temp107 = sy-tabix.
    READ TABLE ls_fixed-t_element INDEX 3 ASSIGNING <temp106>.
    sy-tabix = temp107.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp106>-y = 85.
    lo_fixed = zabaputil_cl_util_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_text_next_page.
    DATA temp108 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp109 LIKE LINE OF temp108.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp110 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp111 LIKE LINE OF temp110.
    DATA lo_fixed TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp112 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp113 LIKE LINE OF temp112.
    " from 250 mm on, four lines of 6.35 mm fit above the bottom margin at
    " 277 mm; the other four go on at the top margin of the next page, and
    " what stood 5 mm below the text follows them at that distance
    ms_form-absolute = abap_true.
    CLEAR temp108.
    CLEAR temp109.
    temp109-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp109-x = 20.
    temp109-y = 250.
    temp109-h = 5.
    temp109-size = `14.4`.
    temp109-text = |A\nB\nC\nD\nE\nF\nG\nH|.
    INSERT temp109 INTO TABLE temp108.
    CLEAR temp109.
    temp109-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp109-x = 20.
    temp109-y = 260.
    temp109-text = `Below`.
    INSERT temp109 INTO TABLE temp108.
    ms_form-t_element = temp108.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp110.
    temp111-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp111-fixed = abap_true.
    temp111-x = 20.
    temp111-y = 250.
    temp111-size = `14.4`.
    temp111-text = |A\nB\nC\nD|.
    INSERT temp111 INTO TABLE temp110.
    ls_fixed-t_element = temp110.
    lo_fixed = zabaputil_cl_util_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).

    CLEAR temp112.
    CLEAR temp113.
    temp113-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp113-fixed = abap_true.
    temp113-x = 20.
    temp113-y = 20.
    temp113-size = `14.4`.
    temp113-text = |E\nF\nG\nH|.
    INSERT temp113 INTO TABLE temp112.
    CLEAR temp113.
    temp113-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp113-fixed = abap_true.
    temp113-x = 20.
    temp113-y = `50.4`.
    temp113-text = `Below`.
    INSERT temp113 INTO TABLE temp112.
    ls_fixed-t_element = temp112.
    lo_fixed = zabaputil_cl_util_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD condition_flow.
    DATA temp114 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp115 LIKE LINE OF temp114.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_without TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `Name`.
    temp115-condition = `NAME`.
    INSERT temp115 INTO TABLE temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `City`.
    temp115-condition = `head.city`.
    INSERT temp115 INTO TABLE temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `Items`.
    temp115-condition = `T_ITEMS`.
    INSERT temp115 INTO TABLE temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `No items`.
    temp115-condition = `!T_ITEMS`.
    INSERT temp115 INTO TABLE temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `Unknown`.
    temp115-condition = `NONE`.
    INSERT temp115 INTO TABLE temp114.
    temp115-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp115-text = `Not unknown`.
    temp115-condition = `! NONE`.
    INSERT temp115 INTO TABLE temp114.
    ms_form-t_element = temp114.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Name` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `City` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `No items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Unknown` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Not unknown` ) ).

    " what is shown moves up: Items is where Name was without Name
    CLEAR ms_data-name.
    lo_without = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_without page = 1 text = `Name` ) ).

    " without data a form shows all it has
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `No items` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Unknown` ) ).
  ENDMETHOD.

  METHOD condition_absolute.
    DATA temp116 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp117 LIKE LINE OF temp116.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp118 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp119 LIKE LINE OF temp118.
    ms_form-absolute = abap_true.
    CLEAR temp116.
    CLEAR temp117.
    temp117-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp117-x = 20.
    temp117-y = 30.
    temp117-text = `Name`.
    temp117-condition = `NAME`.
    INSERT temp117 INTO TABLE temp116.
    CLEAR temp117.
    temp117-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp117-x = 20.
    temp117-y = 40.
    temp117-w = 10.
    temp117-h = 10.
    temp117-condition = `!NAME`.
    INSERT temp117 INTO TABLE temp116.
    CLEAR temp117.
    temp117-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp117-x = 20.
    temp117-y = 50.
    temp117-text = `Every`.
    temp117-every_page = abap_true.
    temp117-condition = `NONE`.
    INSERT temp117 INTO TABLE temp116.
    ms_form-t_element = temp116.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp118.
    temp119-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp119-fixed = abap_true.
    temp119-x = 20.
    temp119-y = 30.
    temp119-text = `Name`.
    INSERT temp119 INTO TABLE temp118.
    ls_fixed-t_element = temp118.
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD hidden_is_not_printed.
    DATA temp120 TYPE ltcl_form=>ty_s_item.
    DATA temp121 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp122 LIKE LINE OF temp121.
    DATA ls_without LIKE ms_form.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_text TYPE string.
    DATA temp30 TYPE xsdboolean.
    DATA temp31 TYPE xsdboolean.
    DATA ls_drawn TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp123> LIKE LINE OF ls_drawn-t_element.
    DATA temp124 LIKE sy-tabix.
    DATA ls_shown LIKE ls_drawn.
    CLEAR temp120.
    temp120-pos = 30.
    INSERT temp120 INTO TABLE ms_data-t_items.
    CLEAR temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-text = `Before`.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-text = `Hidden`.
    temp122-hidden = abap_true.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-text = `With a condition`.
    temp122-hidden = abap_true.
    temp122-condition = `NAME`.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-fixed = abap_true.
    temp122-x = 20.
    temp122-y = 200.
    temp122-text = `Fixed`.
    temp122-hidden = abap_true.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp122-name = `item`.
    temp122-source = `t_items`.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-block = `item`.
    temp122-text = `Item {POS}`.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-block = `item`.
    temp122-text = `Of the block`.
    temp122-hidden = abap_true.
    INSERT temp122 INTO TABLE temp121.
    CLEAR temp122.
    temp122-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp122-text = `After`.
    INSERT temp122 INTO TABLE temp121.
    ms_form-t_element = temp121.

    " in the flow what follows moves up: the form prints as the one without
    " the hidden elements - with data and without
    ls_without = ms_form.
    DELETE ls_without-t_element WHERE hidden = abap_true.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Hidden` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Of the block` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 10` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_pdf_form=>build( val  = ls_without
                                            data = ms_data )->page( 1 )->content( )
        act = lo_pdf->page( 1 )->content( ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>build( ls_without )->page( 1 )->content( )
                                        act = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ) ).

    " the form still has them: its text says so, and reads back the same
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    temp30 = boolc( lv_text CS `<HIDDEN>` ).
    cl_abap_unit_assert=>assert_true( temp30 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form act = zabaputil_cl_util_pdf_form=>parse( lv_text ) ).
    temp31 = boolc( zabaputil_cl_util_pdf_form=>stringify( ls_without ) CS `<HIDDEN>` ).
    cl_abap_unit_assert=>assert_false( temp31 ).

    " on a canvas its space stays empty, and the switch to the canvas keeps it
    ls_drawn = zabaputil_cl_util_pdf_form=>to_absolute( val  = ms_form
                                                         data = ms_data ).
    temp124 = sy-tabix.
    READ TABLE ls_drawn-t_element INDEX 2 ASSIGNING <temp123>.
    sy-tabix = temp124.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_true( <temp123>-hidden ).
    ls_shown = ls_drawn.
    DELETE ls_shown-t_element WHERE hidden = abap_true.
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_pdf_form=>build( val  = ls_shown
                                            data = ms_data )->page( 1 )->content( )
        act = zabaputil_cl_util_pdf_form=>build( val  = ls_drawn
                                            data = ms_data )->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_flow.
    DATA temp125 TYPE ltcl_form=>ty_s_item.
    DATA temp126 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp127 LIKE LINE OF temp126.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_flow TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp128 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp129 LIKE LINE OF temp128.
    CLEAR temp125.
    temp125-pos = 30.
    INSERT temp125 INTO TABLE ms_data-t_items.
    CLEAR temp126.
    CLEAR temp127.
    temp127-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp127-text = `Before`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp127-name = `item`.
    temp127-source = `t_items`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp127-text = `After`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp127-block = `ITEM`.
    temp127-text = `Item {POS}: {TEXT} for {NAME}`.
    INSERT temp127 INTO TABLE temp126.
    CLEAR temp127.
    temp127-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp127-block = `item`.
    temp127-text = `({TEXT})`.
    temp127-condition = `TEXT`.
    INSERT temp127 INTO TABLE temp126.
    ms_form-t_element = temp126.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 10: Nut for Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 20: Bolt for Ada` ) ).
    " the wrapping of the flow joins the words with one blank
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 30: for Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `(Nut)` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `(Bolt)` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `()` ) ).

    " in the flow, in the order of the rows, between Before and After
    ls_flow = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `Before`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `Item 10: Nut for Ada`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `(Nut)`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `Item 20: Bolt for Ada`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `(Bolt)`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `Item 30:  for Ada`.
    INSERT temp129 INTO TABLE temp128.
    temp129-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp129-text = `After`.
    INSERT temp129 INTO TABLE temp128.
    ls_flow-t_element = temp128.
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>build( ls_flow )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_flow_without_data.
    DATA temp130 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp131 LIKE LINE OF temp130.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp130.
    CLEAR temp131.
    temp131-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp131-name = `item`.
    temp131-source = `T_ITEMS`.
    INSERT temp131 INTO TABLE temp130.
    CLEAR temp131.
    temp131-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp131-block = `item`.
    temp131-text = `Item {POS}`.
    INSERT temp131 INTO TABLE temp130.
    ms_form-t_element = temp130.
    " without data the block once, with its placeholders
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item {POS}` ) ).
    " a table without rows: no block
    CLEAR ms_data-t_items.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                           data = ms_data ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_absolute.
    DATA temp132 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp133 LIKE LINE OF temp132.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp134 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp135 LIKE LINE OF temp134.
    " a block of 10 mm per row from 100 mm on; its elements are placed
    " from the top of the block. What stood 5 mm below the first block
    " follows the last one at that distance
    items( 3 ).
    ms_form-absolute = abap_true.
    CLEAR temp132.
    CLEAR temp133.
    temp133-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp133-x = 20.
    temp133-y = 115.
    temp133-text = `Below`.
    INSERT temp133 INTO TABLE temp132.
    CLEAR temp133.
    temp133-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp133-name = `rows`.
    temp133-x = 20.
    temp133-y = 100.
    temp133-h = 10.
    temp133-source = `T_ITEMS`.
    INSERT temp133 INTO TABLE temp132.
    CLEAR temp133.
    temp133-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp133-block = `rows`.
    temp133-x = 30.
    temp133-y = 2.
    temp133-text = `Item {POS}`.
    INSERT temp133 INTO TABLE temp132.
    ms_form-t_element = temp132.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).

    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp134.
    temp135-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp135-fixed = abap_true.
    temp135-x = 30.
    temp135-y = 102.
    temp135-text = `Item 1`.
    INSERT temp135 INTO TABLE temp134.
    temp135-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp135-fixed = abap_true.
    temp135-x = 30.
    temp135-y = 112.
    temp135-text = `Item 2`.
    INSERT temp135 INTO TABLE temp134.
    temp135-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp135-fixed = abap_true.
    temp135-x = 30.
    temp135-y = 122.
    temp135-text = `Item 3`.
    INSERT temp135 INTO TABLE temp134.
    temp135-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp135-fixed = abap_true.
    temp135-x = 20.
    temp135-y = 135.
    temp135-text = `Below`.
    INSERT temp135 INTO TABLE temp134.
    ls_fixed-t_element = temp134.
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>build( ls_fixed )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD repeat_absolute_pages.
    DATA temp136 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp137 LIKE LINE OF temp136.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp138 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp139 LIKE LINE OF temp138.
    DATA lv_first TYPE string.
    " blocks of 10 mm from 100 mm on: 17 fit above the bottom margin at
    " 277 mm, the 18th starts the next page at the top margin
    items( 30 ).
    ms_form-absolute = abap_true.
    CLEAR temp136.
    CLEAR temp137.
    temp137-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp137-name = `rows`.
    temp137-x = 20.
    temp137-y = 100.
    temp137-h = 10.
    temp137-source = `T_ITEMS`.
    INSERT temp137 INTO TABLE temp136.
    CLEAR temp137.
    temp137-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp137-block = `rows`.
    temp137-x = 30.
    temp137-y = 2.
    temp137-text = `Item {POS}`.
    INSERT temp137 INTO TABLE temp136.
    ms_form-t_element = temp136.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Item 17` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 18` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Item 30` ) ).

    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp138.
    temp139-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp139-fixed = abap_true.
    temp139-x = 30.
    temp139-y = 22.
    temp139-text = `Item 18`.
    INSERT temp139 INTO TABLE temp138.
    ls_fixed-t_element = temp138.
    lv_first = zabaputil_cl_util_pdf_form=>build( ls_fixed )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = substring( val = lo_pdf->page( 2 )->content( )
                                                         len = strlen( lv_first ) ) ).
  ENDMETHOD.

  METHOD check_block_and_condition.

    DATA lt_exp TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp140 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp141 LIKE LINE OF temp140.
    DATA temp142 TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp143 LIKE LINE OF temp142.

    " a block names the components of a row - also when the table is
    " empty - and those of the data
    CLEAR ms_data-t_items.
    CLEAR temp140.
    CLEAR temp141.
    temp141-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp141-name = `item`.
    temp141-source = `T_ITEMS`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp141-block = `item`.
    temp141-text = `{POS} {TEXT} {NAME} {PRICE}`.
    temp141-condition = `!TEXT`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp141-block = `lost`.
    temp141-text = `x`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp141-text = `{POS}`.
    temp141-condition = `HEAD-NONE`.
    INSERT temp141 INTO TABLE temp140.
    CLEAR temp141.
    temp141-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp141-name = `bad`.
    temp141-source = `NAME`.
    INSERT temp141 INTO TABLE temp140.
    ms_form-t_element = temp140.
    CLEAR temp142.
    CLEAR temp143.
    temp143-name = `PRICE`.
    temp143-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp143-element = 2.
    INSERT temp143 INTO TABLE temp142.
    CLEAR temp143.
    temp143-name = `lost`.
    temp143-part = zabaputil_cl_util_pdf_form=>cs_part-block.
    temp143-element = 3.
    INSERT temp143 INTO TABLE temp142.
    CLEAR temp143.
    temp143-name = `HEAD-NONE`.
    temp143-part = zabaputil_cl_util_pdf_form=>cs_part-condition.
    temp143-element = 4.
    INSERT temp143 INTO TABLE temp142.
    CLEAR temp143.
    temp143-name = `POS`.
    temp143-part = zabaputil_cl_util_pdf_form=>cs_part-text.
    temp143-element = 4.
    INSERT temp143 INTO TABLE temp142.
    CLEAR temp143.
    temp143-name = `NAME`.
    temp143-part = zabaputil_cl_util_pdf_form=>cs_part-source.
    temp143-element = 5.
    temp143-label = `bad`.
    INSERT temp143 INTO TABLE temp142.
    lt_exp = temp142.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).

  ENDMETHOD.

  METHOD table_options.
    DATA temp144 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp145 LIKE LINE OF temp144.
    DATA temp22 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp23 LIKE LINE OF temp22.
    DATA temp1 TYPE string_table.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp32 TYPE xsdboolean.
    DATA temp33 TYPE xsdboolean.
    CLEAR temp144.
    temp145-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp145-source = `T_ITEMS`.
    CLEAR temp22.
    CLEAR temp23.
    temp23-name = `TEXT`.
    temp23-title = `Item`.
    temp23-width = 40.
    INSERT temp23 INTO TABLE temp22.
    CLEAR temp23.
    temp23-name = `POS`.
    temp23-title = `Pos`.
    temp23-width = 20.
    temp23-align = `R`.
    INSERT temp23 INTO TABLE temp22.
    temp145-t_column = temp22.
    CLEAR temp145-options.
    CLEAR temp1.
    INSERT `POS` INTO TABLE temp1.
    temp145-options-t_sum = temp1.
    temp145-options-total_text = `Summe`.
    temp145-options-zebra = `CCCCCC`.
    INSERT temp145 INTO TABLE temp144.
    ms_form-t_element = temp144.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `30` ) ).
    " the total row is in the bold cut, as the header row
    temp32 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Summe` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp32 ).
    temp33 = boolc( lo_pdf->page( 1 )->content( ) CS `0.8 0.8 0.8 rg` ).
    cl_abap_unit_assert=>assert_true( temp33 ).
  ENDMETHOD.

  METHOD header_footer_areas.
    DATA lt_exp TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp146 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp147 LIKE LINE OF temp146.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp34 TYPE xsdboolean.
    DATA temp35 TYPE xsdboolean.
    DATA temp148 TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    DATA temp149 LIKE LINE OF temp148.

    CLEAR ms_form-header_area.
    ms_form-header_area-left = |{ `{NAME}` }\n{ `{HEAD-CITY}` }|.
    ms_form-header_area-right = `Page {page}`.
    CLEAR ms_form-footer_area.
    ms_form-footer_area-center = `{page}/{pages}`.
    " the letterhead of the first page: a logo, no page number
    ms_form-first_page = abap_true.
    CLEAR ms_form-header_first.
    ms_form-header_first-image = image_rgb( ).
    ms_form-header_first-image_align = `R`.
    ms_form-header_first-image_h = 10.
    CLEAR ms_form-footer_first.
    ms_form-footer_first-left = `Bank {NONE}`.
    CLEAR temp146.
    temp147-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp147 INTO TABLE temp146.
    ms_form-t_element = temp146.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = shown( pdf = lo_pdf page = 1 text = `Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `Bank {NONE}` ) ).
    temp34 = boolc( lo_pdf->page( 1 )->content( ) CS `/I1 Do` ).
    cl_abap_unit_assert=>assert_true( temp34 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Ada` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Bonn` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `Page 2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 2 text = `2/2` ) ).
    temp35 = boolc( lo_pdf->page( 2 )->content( ) CS `/I1 Do` ).
    cl_abap_unit_assert=>assert_false( temp35 ).

    CLEAR temp148.
    temp149-name = `NONE`.
    temp149-part = zabaputil_cl_util_pdf_form=>cs_part-footer.
    INSERT temp149 INTO TABLE temp148.
    lt_exp = temp148.
    cl_abap_unit_assert=>assert_equals( exp = lt_exp
                                        act = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                                            data = ms_data ) ).
  ENDMETHOD.

  METHOD markup_text.
    DATA temp150 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp151 LIKE LINE OF temp150.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp36 TYPE xsdboolean.
    DATA temp37 TYPE xsdboolean.
    CLEAR temp150.
    CLEAR temp151.
    temp151-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp151-markup = abap_true.
    temp151-text = `Dear <b>{NAME}</b>`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp151-fixed = abap_true.
    temp151-markup = abap_true.
    temp151-x = 20.
    temp151-y = 100.
    temp151-w = 50.
    temp151-text = `<i>fixed</i>`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp151-text = `<b>plain</b>`.
    INSERT temp151 INTO TABLE temp150.
    ms_form-t_element = temp150.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp36 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Bold` )->encode( `Ada` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp36 ).
    temp37 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica-Oblique` )->encode( `fixed` ) } Tj| ).
    cl_abap_unit_assert=>assert_true(
        temp37 ).
    " without markup the tags are text
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `<b>plain</b>` ) ).
  ENDMETHOD.

  METHOD justified_fixed_text.
    " two lines in 30 mm: the first is stretched, so its last word ends at
    " the right edge of the box; the last one is not
    DATA temp152 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp153 LIKE LINE OF temp152.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_font TYPE REF TO zabaputil_if_util_pdf_font.
    DATA lv_content TYPE string.
    DATA temp38 TYPE xsdboolean.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    CLEAR temp152.
    temp153-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp153-fixed = abap_true.
    temp153-x = 20.
    temp153-y = 100.
    temp153-w = 30.
    temp153-align = `J`.
    temp153-text = |aaa bbb ccc ddd eee fff ggg\nhhh iii|.
    INSERT temp153 INTO TABLE temp152.
    ms_form-t_element = temp152.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lo_font = lo_pdf->font( `Helvetica` ).
    lv_content = lo_pdf->page( 1 )->content( ).
    " the words are written one by one, the last lines of the paragraphs whole
    temp38 = boolc( lv_content CS |{ lo_font->encode( `aaa` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp38 ).
    temp39 = boolc( lv_content CS |{ lo_font->encode( `hhh iii` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    temp40 = boolc( lv_content CS |{ lo_font->encode( `aaa bbb` ) }| ).
    cl_abap_unit_assert=>assert_false( temp40 ).
  ENDMETHOD.

  METHOD paragraph_options.
    DATA temp154 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp155 LIKE LINE OF temp154.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_plain TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp156 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp157 LIKE LINE OF temp156.
    ms_form-space_after = 5.
    ms_form-keep_lines = 2.
    CLEAR temp154.
    temp155-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp155-text = |a\nb|.
    INSERT temp155 INTO TABLE temp154.
    temp155-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp155-text = `c`.
    INSERT temp155 INTO TABLE temp154.
    ms_form-t_element = temp154.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    ls_plain = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp156.
    CLEAR temp157.
    temp157-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp157-text = `a`.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp157-h = 5.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp157-text = `b`.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp157-h = 5.
    INSERT temp157 INTO TABLE temp156.
    CLEAR temp157.
    temp157-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp157-text = `c`.
    INSERT temp157 INTO TABLE temp156.
    ls_plain-t_element = temp156.
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>build( ls_plain )->page( 1 )->content( )
                                        act = lo_pdf->page( 1 )->content( ) ).
  ENDMETHOD.

  METHOD watermark_and_corners.
    " a watermark on every page, turned and see-through; a rectangle with
    " rounded corners
    DATA temp158 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp159 LIKE LINE OF temp158.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp41 TYPE xsdboolean.
    DATA temp42 TYPE xsdboolean.
    CLEAR temp158.
    CLEAR temp159.
    temp159-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp159-fixed = abap_true.
    temp159-every_page = abap_true.
    temp159-x = 40.
    temp159-y = 200.
    temp159-size = 60.
    temp159-angle = 45.
    temp159-opacity = `0.2`.
    temp159-color = `CC0000`.
    temp159-text = `DRAFT`.
    INSERT temp159 INTO TABLE temp158.
    CLEAR temp159.
    temp159-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp159-fixed = abap_true.
    temp159-x = 20.
    temp159-y = 20.
    temp159-w = 50.
    temp159-h = 20.
    temp159-radius = 3.
    INSERT temp159 INTO TABLE temp158.
    ms_form-t_element = temp158.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp41 = boolc( lv_content CS |q\n/GS200_200 gs\n0.707 0.707 -0.707 0.707 | ).
    cl_abap_unit_assert=>assert_true( temp41 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( pdf = lo_pdf page = 1 text = `DRAFT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = count( val = lv_content sub = | c\n| ) ).
    " the rectangle is not inside the graphics state of the watermark
    temp42 = boolc( lv_content CS |Q\n| ).
    cl_abap_unit_assert=>assert_true( temp42 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_content sub = `/GS200_200 gs` ) ).
  ENDMETHOD.

  METHOD barcode_elements.
    " in the flow at the left margin, moving the flow on; at a fixed
    " position in its box; its text with placeholders
    DATA temp160 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp161 LIKE LINE OF temp160.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp43 TYPE xsdboolean.
    DATA ls_flow TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp162 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp163 LIKE LINE OF temp162.
    DATA lv_below TYPE string.
    DATA temp44 TYPE xsdboolean.
    DATA temp45 TYPE xsdboolean.
    FIELD-SYMBOLS <temp164> LIKE LINE OF ms_form-t_element.
    DATA temp165 LIKE sy-tabix.
    DATA lt_unknown TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    FIELD-SYMBOLS <temp166> LIKE LINE OF lt_unknown.
    DATA temp167 LIKE sy-tabix.
    CLEAR temp160.
    CLEAR temp161.
    temp161-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp161-symbology = `CODE128`.
    temp161-text = `{NAME}-{NUMBER}`.
    temp161-w = 60.
    temp161-h = 15.
    INSERT temp161 INTO TABLE temp160.
    CLEAR temp161.
    temp161-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp161-text = `below`.
    INSERT temp161 INTO TABLE temp160.
    CLEAR temp161.
    temp161-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp161-fixed = abap_true.
    temp161-symbology = `QR`.
    temp161-text = `{HEAD-CITY}`.
    temp161-x = 150.
    temp161-y = 20.
    temp161-w = 30.
    INSERT temp161 INTO TABLE temp160.
    ms_form-t_element = temp160.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    " the bars of Ada-4711 start at the left margin, 20 mm from the top
    temp43 = boolc( lv_content CS `56.693 742.677 ` ).
    cl_abap_unit_assert=>assert_true( temp43 ).
    " below it: the flow 15 mm further down
    ls_flow = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp162.
    CLEAR temp163.
    temp163-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp163-h = 15.
    INSERT temp163 INTO TABLE temp162.
    CLEAR temp163.
    temp163-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp163-text = `below`.
    INSERT temp163 INTO TABLE temp162.
    ls_flow-t_element = temp162.
    lv_below = zabaputil_cl_util_pdf_form=>build( ls_flow )->page( 1 )->content( ).
    temp44 = boolc( lv_content CS lv_below ).
    cl_abap_unit_assert=>assert_true( temp44 ).
    " the QR code of Bonn: 21 modules in 30 mm, square
    cl_abap_unit_assert=>assert_equals( exp = 21 act = lines( zabaputil_cl_util_pdf_barcode=>qr( `Bonn` ) ) ).
    temp45 = boolc( lv_content CS `425.197 ` ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    " a placeholder the data does not have is reported
    temp165 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp164>.
    sy-tabix = temp165.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp164>-text = `{NONE}`.
    lt_unknown = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                     data = ms_data ).
    temp167 = sy-tabix.
    READ TABLE lt_unknown INDEX 1 ASSIGNING <temp166>.
    sy-tabix = temp167.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NONE`
                                        act = <temp166>-name ).
  ENDMETHOD.

  METHOD bookmark_headings.
    " headings in the flow and at a fixed position are entries of the outline
    DATA lv_hex TYPE string.
    DATA temp168 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp169 LIKE LINE OF temp168.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp46 TYPE xsdboolean.
    DATA temp47 TYPE xsdboolean.
    DATA temp48 TYPE xsdboolean.
    CLEAR temp168.
    CLEAR temp169.
    temp169-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp169-text = `Chapter {NAME}`.
    temp169-bookmark = 1.
    INSERT temp169 INTO TABLE temp168.
    CLEAR temp169.
    temp169-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp169 INTO TABLE temp168.
    CLEAR temp169.
    temp169-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp169-text = `Section`.
    temp169-bookmark = 2.
    INSERT temp169 INTO TABLE temp168.
    CLEAR temp169.
    temp169-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp169-text = `plain`.
    INSERT temp169 INTO TABLE temp168.
    ms_form-t_element = temp168.
    lv_hex = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                           data = ms_data )->render( ).
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_hex = lo_pdf->render( ).
    temp46 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/PageMode /UseOutlines` ) ).
    cl_abap_unit_assert=>assert_true( temp46 ).
    temp47 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |/Title <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Chapter Ada` ) }>| ) ).
    cl_abap_unit_assert=>assert_true(
        temp47 ).
    temp48 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |/Title <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `plain` ) }>| ) ).
    cl_abap_unit_assert=>assert_false(
        temp48 ).
  ENDMETHOD.

  METHOD text_of_new_fields.
    DATA temp170 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp171 LIKE LINE OF temp170.
    DATA temp3 TYPE string_table.
    " what an editor sets beyond the elements of old comes back from the text
    CLEAR ms_form-header_area.
    ms_form-header_area-left = |A\nB|.
    ms_form-header_area-right = `{page}`.
    ms_form-header_area-size = 9.
    ms_form-header_area-image = image_rgb( ).
    ms_form-header_area-image_align = `R`.
    ms_form-header_area-image_h = 10.
    ms_form-first_page = abap_true.
    CLEAR ms_form-footer_first.
    ms_form-footer_first-center = `first`.
    ms_form-space_after = `2.5`.
    ms_form-keep_lines = 2.
    ms_form-background = image_rgb( ).
    CLEAR temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp171-text = `<b>x</b>`.
    temp171-markup = abap_true.
    temp171-condition = `!NAME`.
    temp171-bookmark = 2.
    temp171-angle = 45.
    temp171-opacity = `0.5`.
    temp171-align = `J`.
    INSERT temp171 INTO TABLE temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
    temp171-name = `item`.
    temp171-source = `T_ITEMS`.
    temp171-h = 10.
    INSERT temp171 INTO TABLE temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp171-block = `item`.
    temp171-text = `{POS}`.
    INSERT temp171 INTO TABLE temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp171-radius = 3.
    temp171-w = 10.
    temp171-h = 10.
    INSERT temp171 INTO TABLE temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp171-symbology = `QR`.
    temp171-text = `{NAME}`.
    temp171-w = 20.
    INSERT temp171 INTO TABLE temp170.
    CLEAR temp171.
    temp171-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp171-source = `T_ITEMS`.
    CLEAR temp171-options.
    CLEAR temp3.
    INSERT `POS` INTO TABLE temp3.
    temp171-options-t_sum = temp3.
    temp171-options-group = `TEXT`.
    temp171-options-carry = abap_true.
    temp171-options-zebra = `EEEEEE`.
    temp171-options-border = `ROWS`.
    temp171-options-total_text = `Summe`.
    INSERT temp171 INTO TABLE temp170.
    ms_form-t_element = temp170.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( zabaputil_cl_util_pdf_form=>stringify( ms_form ) ) ).
  ENDMETHOD.

  METHOD absolute_pushed_over.
    DATA temp172 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp173 LIKE LINE OF temp172.
    DATA temp24 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp25 LIKE LINE OF temp24.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA ls_fixed TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp174 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp175 LIKE LINE OF temp174.
    DATA lo_fixed TYPE REF TO zabaputil_cl_util_pdf.
    " an element the table pushed over the bottom margin starts the next
    " page at the top margin, and what was below it follows at its distance
    items( 10 ).
    ms_form-absolute = abap_true.
    CLEAR temp172.
    CLEAR temp173.
    temp173-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp173-x = 10.
    temp173-y = 115.
    temp173-h = 160.
    temp173-text = `Box`.
    INSERT temp173 INTO TABLE temp172.
    CLEAR temp173.
    temp173-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp173-x = 10.
    temp173-y = 125.
    temp173-text = `After`.
    INSERT temp173 INTO TABLE temp172.
    CLEAR temp173.
    temp173-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp173-x = 20.
    temp173-y = 100.
    temp173-w = 100.
    temp173-h = 10.
    temp173-source = `t_items`.
    CLEAR temp24.
    temp25-name = `pos`.
    temp25-title = `Pos`.
    temp25-width = 20.
    temp25-align = `R`.
    INSERT temp25 INTO TABLE temp24.
    temp173-t_column = temp24.
    INSERT temp173 INTO TABLE temp172.
    ms_form-t_element = temp172.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_pdf->page_count( ) ).

    " the second page is the page of two fixed texts, 20 and 30 mm from the top
    ls_fixed = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp174.
    temp175-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp175-fixed = abap_true.
    temp175-x = 10.
    temp175-y = 20.
    temp175-text = `Box`.
    INSERT temp175 INTO TABLE temp174.
    temp175-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp175-fixed = abap_true.
    temp175-x = 10.
    temp175-y = 30.
    temp175-text = `After`.
    INSERT temp175 INTO TABLE temp174.
    ls_fixed-t_element = temp174.
    lo_fixed = zabaputil_cl_util_pdf_form=>build( ls_fixed ).
    cl_abap_unit_assert=>assert_equals( exp = lo_fixed->page( 1 )->content( )
                                        act = lo_pdf->page( 2 )->content( ) ).
  ENDMETHOD.

  METHOD absolute_every_page.
    DATA temp176 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp177 LIKE LINE OF temp176.
    DATA temp26 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp27 LIKE LINE OF temp26.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp49 TYPE xsdboolean.
    items( 80 ).
    ms_form-absolute = abap_true.
    CLEAR temp176.
    CLEAR temp177.
    temp177-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp177-every_page = abap_true.
    temp177-x = 150.
    temp177-y = 10.
    temp177-text = `Letterhead`.
    INSERT temp177 INTO TABLE temp176.
    CLEAR temp177.
    temp177-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp177-x = 20.
    temp177-y = 100.
    temp177-w = 100.
    temp177-h = 10.
    temp177-source = `t_items`.
    CLEAR temp26.
    temp27-name = `pos`.
    temp27-title = `Pos`.
    temp27-width = 20.
    temp27-align = `R`.
    INSERT temp27 INTO TABLE temp26.
    temp177-t_column = temp26.
    INSERT temp177 INTO TABLE temp176.
    ms_form-t_element = temp176.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    temp49 = boolc( lo_pdf->page_count( ) > 1 ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    DO lo_pdf->page_count( ) TIMES.
      cl_abap_unit_assert=>assert_equals( exp = 1
                                          act = shown( pdf  = lo_pdf
                                                       page = sy-index
                                                       text = `Letterhead` ) ).
    ENDDO.
  ENDMETHOD.

  METHOD text_keeps_blanks.
    " blanks in a row, at the start and at the end of a text are the text's
    " own; what stands around the form is not
    DATA temp178 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp179 LIKE LINE OF temp178.
    DATA lv_text TYPE string.
    CLEAR temp178.
    temp179-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp179-text = `  Aisle {AISLE}    Level {LEVEL}  `.
    INSERT temp179 INTO TABLE temp178.
    ms_form-t_element = temp178.
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( |\n  { lv_text }\n| ) ).
  ENDMETHOD.

  METHOD to_absolute_places.
    " the flow laid out once more: each element where it began, as wide as
    " the margins leave, as high as it was; a space is the distance between
    " two, a page break begins the page again at its top margin
    DATA temp180 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp181 LIKE LINE OF temp180.
    DATA ls_absolute TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ls_a TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp28> LIKE LINE OF ls_absolute-t_element.
    DATA temp29 LIKE sy-tabix.
    DATA ls_b TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_absolute-t_element.
    DATA temp31 LIKE sy-tabix.
    DATA ls_rule TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_absolute-t_element.
    DATA temp33 LIKE sy-tabix.
    DATA ls_box TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_absolute-t_element.
    DATA temp35 LIKE sy-tabix.
    DATA ls_c TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_absolute-t_element.
    DATA temp37 LIKE sy-tabix.
    DATA temp50 TYPE xsdboolean.
    CLEAR temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp181-name = `a`.
    temp181-text = `a`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-spacer.
    temp181-h = 30.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp181-name = `b`.
    temp181-text = `b`.
    temp181-align = `R`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-line.
    temp181-name = `rule`.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp181-name = `box`.
    temp181-x = 5.
    temp181-y = 6.
    temp181-w = 7.
    temp181-h = 8.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp181 INTO TABLE temp180.
    CLEAR temp181.
    temp181-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp181-name = `c`.
    temp181-text = `c`.
    INSERT temp181 INTO TABLE temp180.
    ms_form-t_element = temp180.
    ls_absolute = zabaputil_cl_util_pdf_form=>to_absolute( ms_form ).

    cl_abap_unit_assert=>assert_true( ls_absolute-absolute ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_absolute-t_element ) ).
    temp29 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_a = <temp28>.
    temp31 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_b = <temp30>.
    temp33 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 3 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_rule = <temp32>.
    temp35 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 4 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_box = <temp34>.
    temp37 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 5 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_c = <temp36>.

    " one line of 10 points is 12.5 points high: 4.41 mm
    cl_abap_unit_assert=>assert_equals( exp = `a 20.00 20.00 170.00 4.41`
                                        act = |{ ls_a-name } { ls_a-x } { ls_a-y } { ls_a-w } { ls_a-h }| ).
    cl_abap_unit_assert=>assert_equals( exp = `b 20.00 54.41 170.00 4.41 R`
                                        act = |{ ls_b-name } { ls_b-x } { ls_b-y } { ls_b-w } { ls_b-h } { ls_b-align }| ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = ls_b-fixed ).
    " a line of no height across the margins, below b
    temp50 = boolc( ls_rule-y > ls_b-y + ls_b-h AND ls_rule-y < ls_b-y + ls_b-h + 5 ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    cl_abap_unit_assert=>assert_equals( exp = `rule 20.00 170.00 0.00`
                                        act = |{ ls_rule-name } { ls_rule-x } { ls_rule-w } { ls_rule-h }| ).
    " what had a position keeps it
    cl_abap_unit_assert=>assert_equals( exp = `box 5.00 6.00 7.00 8.00`
                                        act = |{ ls_box-name } { ls_box-x } { ls_box-y } { ls_box-w } { ls_box-h }| ).
    " c is the first line of page 2
    cl_abap_unit_assert=>assert_equals( exp = `c 20.00 20.00`
                                        act = |{ ls_c-name } { ls_c-x } { ls_c-y }| ).
  ENDMETHOD.

  METHOD to_absolute_with_data.
    " a table is as high as its rows with the data, the text below follows
    DATA temp182 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp183 LIKE LINE OF temp182.
    DATA temp38 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp39 LIKE LINE OF temp38.
    DATA ls_one TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ls_more LIKE ms_data.
    DATA ls_two TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ls_table TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp40> LIKE LINE OF ls_one-t_element.
    DATA temp41 LIKE sy-tabix.
    DATA ls_below TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp42> LIKE LINE OF ls_one-t_element.
    DATA temp43 LIKE sy-tabix.
    DATA temp51 TYPE xsdboolean.
    FIELD-SYMBOLS <temp184> LIKE LINE OF ls_two-t_element.
    DATA temp185 LIKE sy-tabix.
    DATA temp52 TYPE xsdboolean.
    CLEAR temp182.
    CLEAR temp183.
    temp183-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp183-name = `items`.
    temp183-source = `t_items`.
    CLEAR temp38.
    temp39-name = `pos`.
    temp39-title = `Pos`.
    temp39-width = 20.
    temp39-align = `R`.
    INSERT temp39 INTO TABLE temp38.
    temp39-name = `text`.
    temp39-title = `Item`.
    temp39-width = 0.
    temp39-align = `L`.
    INSERT temp39 INTO TABLE temp38.
    temp183-t_column = temp38.
    INSERT temp183 INTO TABLE temp182.
    CLEAR temp183.
    temp183-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp183-name = `below`.
    temp183-text = `Total {NUMBER}`.
    INSERT temp183 INTO TABLE temp182.
    ms_form-t_element = temp182.

    ls_one = zabaputil_cl_util_pdf_form=>to_absolute( val  = ms_form
                                                       data = ms_data ).
    ls_more = ms_data.
    INSERT LINES OF ms_data-t_items INTO TABLE ls_more-t_items.
    ls_two = zabaputil_cl_util_pdf_form=>to_absolute( val  = ms_form
                                                       data = ls_more ).

    temp41 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 1 ASSIGNING <temp40>.
    sy-tabix = temp41.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp40>.
    temp43 = sy-tabix.
    READ TABLE ls_one-t_element INDEX 2 ASSIGNING <temp42>.
    sy-tabix = temp43.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_below = <temp42>.
    cl_abap_unit_assert=>assert_equals( exp = `items T_ITEMS`
                                        act = |{ ls_table-name } { to_upper( ls_table-source ) }| ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_table-t_column ) ).
    temp51 = boolc( ls_table-h > 0 ).
    cl_abap_unit_assert=>assert_true( temp51 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_table-y + ls_table-h
                                        act = ls_below-y ).
    " twice the rows: a higher table
    temp185 = sy-tabix.
    READ TABLE ls_two-t_element INDEX 1 ASSIGNING <temp184>.
    sy-tabix = temp185.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp52 = boolc( <temp184>-h > ls_table-h ).
    cl_abap_unit_assert=>assert_true( temp52 ).
  ENDMETHOD.

  METHOD to_absolute_unchanged.
    DATA temp186 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp187 LIKE LINE OF temp186.
    ms_form-absolute = abap_true.
    CLEAR temp186.
    temp187-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp187-x = 10.
    temp187-y = 30.
    temp187-text = `Here`.
    INSERT temp187 INTO TABLE temp186.
    ms_form-t_element = temp186.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>to_absolute( ms_form ) ).
  ENDMETHOD.

  METHOD barcode_fixed.
    " the bars of the resolved text, 40 mm wide, and the text below them
    DATA temp188 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp189 LIKE LINE OF temp188.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp53 TYPE xsdboolean.
    CLEAR temp188.
    temp189-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp189-fixed = abap_true.
    temp189-x = 20.
    temp189-y = 30.
    temp189-w = 40.
    temp189-h = 20.
    temp189-size = 8.
    temp189-text = `{NUMBER}`.
    INSERT temp189 INTO TABLE temp188.
    ms_form-t_element = temp188.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `4711` ) ).
    " the first bar at the left edge: two of 57 modules of 40 mm
    temp53 = boolc( lv_content CS `56.693 ` ).
    cl_abap_unit_assert=>assert_true( temp53 ).
  ENDMETHOD.

  METHOD barcode_ean13_readable.
    " twelve digits: the bars carry the check digit, and so does the text
    DATA temp190 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp191 LIKE LINE OF temp190.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CLEAR temp190.
    temp191-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp191-symbology = `EAN13`.
    temp191-fixed = abap_true.
    temp191-x = 20.
    temp191-y = 30.
    temp191-w = 40.
    temp191-h = 20.
    temp191-size = 8.
    temp191-text = `400638133393`.
    INSERT temp191 INTO TABLE temp190.
    ms_form-t_element = temp190.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `4006381333931` ) ).
  ENDMETHOD.

  METHOD barcode_in_the_flow.
    " 0.33 mm a module without a width, 15 mm high without a height: the
    " text behind it starts 15 mm lower
    DATA temp192 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp193 LIKE LINE OF temp192.
    DATA ls_absolute TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ls_bar TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp44> LIKE LINE OF ls_absolute-t_element.
    DATA temp45 LIKE sy-tabix.
    FIELD-SYMBOLS <temp194> LIKE LINE OF ls_absolute-t_element.
    DATA temp195 LIKE sy-tabix.
    CLEAR temp192.
    CLEAR temp193.
    temp193-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp193-text = `4711`.
    INSERT temp193 INTO TABLE temp192.
    CLEAR temp193.
    temp193-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp193-name = `after`.
    temp193-text = `after`.
    INSERT temp193 INTO TABLE temp192.
    ms_form-t_element = temp192.
    ls_absolute = zabaputil_cl_util_pdf_form=>to_absolute( ms_form ).
    temp45 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 1 ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_bar = <temp44>.
    cl_abap_unit_assert=>assert_equals( exp = `20.00 20.00 18.81 15.00`
                                        act = |{ ls_bar-x } { ls_bar-y } { ls_bar-w } { ls_bar-h }| ).
    temp195 = sy-tabix.
    READ TABLE ls_absolute-t_element INDEX 2 ASSIGNING <temp194>.
    sy-tabix = temp195.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `35.00`
                                        act = |{ <temp194>-y }| ).
    cl_abap_unit_assert=>assert_equals(
        exp = 16
        act = count( val = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( )
                     sub = ` re f` ) ).
  ENDMETHOD.

  METHOD barcode_absolute.
    DATA temp196 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp197 LIKE LINE OF temp196.
    DATA lv_content TYPE string.
    DATA temp54 TYPE xsdboolean.
    ms_form-absolute = abap_true.
    CLEAR temp196.
    temp197-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp197-x = 100.
    temp197-y = 50.
    temp197-h = 10.
    temp197-text = `(00)340123450000000018`.
    INSERT temp197 INTO TABLE temp196.
    ms_form-t_element = temp196.
    lv_content = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ).
    temp54 = boolc( count( val = lv_content sub = ` re f` ) > 20 ).
    cl_abap_unit_assert=>assert_true( temp54 ).
  ENDMETHOD.

  METHOD barcode_column.
    " a column of the table as Code 128: bars in every row, no text
    DATA temp198 TYPE ltcl_form=>ty_s_data-t_items.
    DATA temp199 LIKE LINE OF temp198.
    DATA temp200 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp201 LIKE LINE OF temp200.
    DATA temp46 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp47 LIKE LINE OF temp46.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA lv_bars TYPE i.
    DATA temp55 TYPE xsdboolean.
    FIELD-SYMBOLS <temp202> LIKE LINE OF ms_form-t_element.
    DATA temp203 LIKE sy-tabix.
    FIELD-SYMBOLS <temp48> LIKE LINE OF <temp202>-t_column.
    DATA temp49 LIKE sy-tabix.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp204> LIKE LINE OF ls_form-t_element.
    DATA temp205 LIKE sy-tabix.
    FIELD-SYMBOLS <temp50> LIKE LINE OF <temp204>-t_column.
    DATA temp51 LIKE sy-tabix.
    FIELD-SYMBOLS <temp206> LIKE LINE OF ls_form-t_element.
    DATA temp207 LIKE sy-tabix.
    FIELD-SYMBOLS <temp52> LIKE LINE OF <temp206>-t_column.
    DATA temp53 LIKE sy-tabix.
    CLEAR temp198.
    temp199-pos = 1.
    temp199-text = `LOT42`.
    INSERT temp199 INTO TABLE temp198.
    temp199-pos = 2.
    temp199-text = `LOT43`.
    INSERT temp199 INTO TABLE temp198.
    ms_data-t_items = temp198.
    CLEAR temp200.
    temp201-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp201-source = `T_ITEMS`.
    CLEAR temp46.
    CLEAR temp47.
    temp47-name = `POS`.
    temp47-title = `Pos`.
    temp47-width = 20.
    INSERT temp47 INTO TABLE temp46.
    CLEAR temp47.
    temp47-name = `TEXT`.
    temp47-title = `Lot`.
    temp47-symbology = `CODE128`.
    temp47-height = 8.
    INSERT temp47 INTO TABLE temp46.
    temp201-t_column = temp46.
    INSERT temp201 INTO TABLE temp200.
    ms_form-t_element = temp200.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lv_bars = 1 + count( val = zabaputil_cl_util_pdf_barcode=>code128( `LOT42` )
                               sub = `01` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 * lv_bars
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).
    temp55 = boolc( lv_content CS lo_pdf->font( )->encode( `LOT42` ) ).
    cl_abap_unit_assert=>assert_false( temp55 ).

    " without data the rows are the placeholders, as texts - also those an
    " EAN-13 could not encode
    temp203 = sy-tabix.
    READ TABLE ms_form-t_element INDEX 1 ASSIGNING <temp202>.
    sy-tabix = temp203.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp49 = sy-tabix.
    READ TABLE <temp202>-t_column INDEX 2 ASSIGNING <temp48>.
    sy-tabix = temp49.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp48>-symbology = `EAN13`.
    lv_content = zabaputil_cl_util_pdf_form=>build( ms_form )->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = count( val = lv_content
                                                     sub = ` re f` ) ).

    " the text of the form keeps the column's barcode
    ls_form = zabaputil_cl_util_pdf_form=>parse( zabaputil_cl_util_pdf_form=>stringify( ms_form ) ).
    temp205 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp204>.
    sy-tabix = temp205.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp51 = sy-tabix.
    READ TABLE <temp204>-t_column INDEX 2 ASSIGNING <temp50>.
    sy-tabix = temp51.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `EAN13`
                                        act = <temp50>-symbology ).
    temp207 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp206>.
    sy-tabix = temp207.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp53 = sy-tabix.
    READ TABLE <temp206>-t_column INDEX 2 ASSIGNING <temp52>.
    sy-tabix = temp53.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `8.00`
                                        act = |{ <temp52>-height }| ).
  ENDMETHOD.

  METHOD barcode_readable_gs1.
    DATA temp208 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp209 LIKE LINE OF temp208.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp56 TYPE xsdboolean.
    " below the bars the SSCC reads with the check digit the bars encode
    ms_form-absolute = abap_true.
    CLEAR temp208.
    temp209-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp209-x = 100.
    temp209-y = 50.
    temp209-h = 20.
    temp209-size = 8.
    temp209-text = `(00)34012345000000001`.
    INSERT temp209 INTO TABLE temp208.
    ms_form-t_element = temp208.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    temp56 = boolc( lv_content CS lo_pdf->font( )->encode( `(00)340123450000000017` ) ).
    cl_abap_unit_assert=>assert_true( temp56 ).
  ENDMETHOD.

  METHOD placeholders_of_a_text.
    DATA lt_name TYPE string_table.
    FIELD-SYMBOLS <temp210> LIKE LINE OF lt_name.
    DATA temp211 LIKE sy-tabix.
    FIELD-SYMBOLS <temp212> LIKE LINE OF lt_name.
    DATA temp213 LIKE sy-tabix.
    DATA temp214 TYPE string_table.
    lt_name = zabaputil_cl_util_pdf_form=>placeholders( `{name}, { Head-City }: {NAME} {} {open` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_name ) ).
    temp211 = sy-tabix.
    READ TABLE lt_name INDEX 1 ASSIGNING <temp210>.
    sy-tabix = temp211.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = <temp210> ).
    temp213 = sy-tabix.
    READ TABLE lt_name INDEX 2 ASSIGNING <temp212>.
    sy-tabix = temp213.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-CITY` act = <temp212> ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_form=>placeholders( `no name` ) ).
    " the name of a placeholder with a format, without the format
    CLEAR temp214.
    INSERT `BSTDK` INTO TABLE temp214.
    INSERT `NETWR` INTO TABLE temp214.
    cl_abap_unit_assert=>assert_equals( exp = temp214
                                        act = zabaputil_cl_util_pdf_form=>placeholders( `{BSTDK:date} {netwr:amount:WAERS}` ) ).
  ENDMETHOD.

  METHOD sample_by_type.
    TYPES:
      BEGIN OF ty_s_inner,
        text TYPE string,
      END OF ty_s_inner.
    TYPES:
      BEGIN OF ty_s_row,
        key  TYPE i,
        text TYPE c LENGTH 10,
      END OF ty_s_row.
    TYPES:
      BEGIN OF ty_s_sample,
        name     TYPE string,
        code     TYPE c LENGTH 3,
        number   TYPE n LENGTH 4,
        day      TYPE d,
        time     TYPE t,
        count    TYPE i,
        amount   TYPE p LENGTH 8 DECIMALS 2,
        digit    TYPE p LENGTH 1 DECIMALS 0,
        bytes    TYPE xstring,
        inner    TYPE ty_s_inner,
        t_text   TYPE string_table,
        t_sorted TYPE SORTED TABLE OF ty_s_row WITH UNIQUE KEY key,
      END OF ty_s_sample.
    DATA ls_sample TYPE ty_s_sample.
    DATA temp216 TYPE string_table.
    FIELD-SYMBOLS <temp218> LIKE LINE OF ls_sample-t_sorted.
    DATA temp219 LIKE sy-tabix.

    zabaputil_cl_util_pdf_form=>sample( CHANGING data = ls_sample ).
    cl_abap_unit_assert=>assert_equals( exp = `NAME` act = ls_sample-name ).
    " a short field takes what fits of its name
    cl_abap_unit_assert=>assert_equals( exp = `COD` act = ls_sample-code ).
    cl_abap_unit_assert=>assert_equals( exp = `0001` act = ls_sample-number ).
    cl_abap_unit_assert=>assert_equals( exp = `20260131` act = ls_sample-day ).
    cl_abap_unit_assert=>assert_equals( exp = `120000` act = ls_sample-time ).
    cl_abap_unit_assert=>assert_equals( exp = 10 act = ls_sample-count ).
    cl_abap_unit_assert=>assert_equals( exp = `12.50` act = |{ ls_sample-amount }| ).
    " 12.5 does not fit one digit: the field stays empty rather than wrong
    cl_abap_unit_assert=>assert_initial( ls_sample-digit ).
    cl_abap_unit_assert=>assert_initial( ls_sample-bytes ).
    cl_abap_unit_assert=>assert_equals( exp = `TEXT` act = ls_sample-inner-text ).
    " a table: three rows, each field with the number of its row
    CLEAR temp216.
    INSERT `T_TEXT 1` INTO TABLE temp216.
    INSERT `T_TEXT 2` INTO TABLE temp216.
    INSERT `T_TEXT 3` INTO TABLE temp216.
    cl_abap_unit_assert=>assert_equals( exp = temp216
                                        act = ls_sample-t_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_sample-t_sorted ) ).
    temp219 = sy-tabix.
    READ TABLE ls_sample-t_sorted WITH KEY key = 20 ASSIGNING <temp218>.
    sy-tabix = temp219.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TEXT 2` act = <temp218>-text ).
  ENDMETHOD.

  METHOD sample_keeps_what_is_set.
    " an object: its public attributes, and only the ones that are initial
    DATA lo_data TYPE REF TO lcl_data.
    CREATE OBJECT lo_data TYPE lcl_data.
    zabaputil_cl_util_pdf_form=>sample( CHANGING data = lo_data ).
    cl_abap_unit_assert=>assert_equals( exp = `visible` act = lo_data->shown ).
    cl_abap_unit_assert=>assert_equals( exp = `Bonn` act = lo_data->head-city ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lo_data->t_rows ) ).
    cl_abap_unit_assert=>assert_not_bound( lo_data->other ).
    cl_abap_unit_assert=>assert_equals( exp = `{HIDDEN}`
                                        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{HIDDEN}`
                                                                              data = lo_data ) ).
  ENDMETHOD.

  METHOD text_of_a_form.
    DATA temp220 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp221 LIKE LINE OF temp220.
    DATA temp54 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp55 LIKE LINE OF temp54.
    DATA lv_text TYPE string.
    DATA temp57 TYPE xsdboolean.
    " a form comes back from its text as it went in - with everything a
    " text can hold that XML or an ABAP literal has a meaning for
    ms_form-name = `NOTE`.
    ms_form-absolute = abap_true.
    ms_form-margin_left = `12.5`.
    CLEAR temp220.
    CLEAR temp221.
    temp221-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp221-name = `Odd`.
    temp221-x = 20.
    temp221-y = `95.25`.
    temp221-size = 16.
    temp221-text = |a < b & c > d, <FILL/> "quoted" `tick` 'single' \{X\}\nsecond line\r\n\ttab, &#10; end|.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp221-source = `T_ITEMS`.
    temp221-every_page = abap_true.
    CLEAR temp54.
    CLEAR temp55.
    temp55-name = `POS`.
    temp55-title = `Pos`.
    temp55-width = 20.
    temp55-align = `R`.
    INSERT temp55 INTO TABLE temp54.
    CLEAR temp55.
    temp55-name = `TEXT`.
    INSERT temp55 INTO TABLE temp54.
    temp221-t_column = temp54.
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp221-image = image_rgb( ).
    INSERT temp221 INTO TABLE temp220.
    CLEAR temp221.
    temp221-type = zabaputil_cl_util_pdf_form=>cs_type-page_break.
    INSERT temp221 INTO TABLE temp220.
    ms_form-t_element = temp220.
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( lv_text ) ).
    " one line of printable characters: it is kept in ABAP literals
    temp57 = boolc( lv_text CA |\n\r\t| ).
    cl_abap_unit_assert=>assert_false( temp57 ).
  ENDMETHOD.

  METHOD text_without_initial.
    " what is initial is not written: the text is kept in a source code
    DATA temp222 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp223 LIKE LINE OF temp222.
    DATA lv_text TYPE string.
    DATA temp58 TYPE xsdboolean.
    DATA temp59 TYPE xsdboolean.
    DATA temp60 TYPE xsdboolean.
    DATA temp61 TYPE xsdboolean.
    DATA temp62 TYPE xsdboolean.
    DATA temp63 TYPE xsdboolean.
    CLEAR temp222.
    temp223-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp223-text = `Hello`.
    INSERT temp223 INTO TABLE temp222.
    ms_form-t_element = temp222.
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    temp58 = boolc( lv_text CS `<TEXT>Hello</TEXT>` ).
    cl_abap_unit_assert=>assert_true( temp58 ).
    temp59 = boolc( lv_text CS `<FORMAT>A4</FORMAT>` ).
    cl_abap_unit_assert=>assert_true( temp59 ).
    temp60 = boolc( lv_text CS `<FILL` ).
    cl_abap_unit_assert=>assert_false( temp60 ).
    temp61 = boolc( lv_text CS `<T_COLUMN` ).
    cl_abap_unit_assert=>assert_false( temp61 ).
    temp62 = boolc( lv_text CS `<HEADER` ).
    cl_abap_unit_assert=>assert_false( temp62 ).
    temp63 = boolc( lv_text CS `/>` ).
    cl_abap_unit_assert=>assert_false( temp63 ).
    " the whole text: the page, and the one thing the element has
    cl_abap_unit_assert=>assert_equals(
        exp = `<form version="1"><FORMAT>A4</FORMAT><ORIENTATION>P</ORIENTATION>` &&
              `<MARGIN_LEFT>20.00</MARGIN_LEFT><MARGIN_TOP>20.00</MARGIN_TOP>` &&
              `<MARGIN_RIGHT>20.00</MARGIN_RIGHT><MARGIN_BOTTOM>20.00</MARGIN_BOTTOM>` &&
              `<T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>Hello</TEXT></item></T_ELEMENT></form>`
        act = lv_text ).
  ENDMETHOD.

  METHOD text_read_tolerantly.
    " written by hand, or by another release: line breaks between the
    " elements, an empty element, a component and a whole table the form
    " does not have, a row without anything
    DATA lv_text TYPE string.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp224> LIKE LINE OF ls_form-t_element.
    DATA temp225 LIKE sy-tabix.
    FIELD-SYMBOLS <temp226> LIKE LINE OF ls_form-t_element.
    DATA temp227 LIKE sy-tabix.
    FIELD-SYMBOLS <temp228> LIKE LINE OF ls_form-t_element.
    DATA temp229 LIKE sy-tabix.
    DATA temp64 TYPE xsdboolean.
    lv_text = |<form version="9">\n  <FORMAT>A5</FORMAT>\n  <HEADER/>\n  <LATER>new</LATER>\n| &&
                    |  <T_LATER><item><A>1</A><T_B><item>2</item></T_B></item></T_LATER>\n| &&
                    |  <MARGIN_TOP>-7.5</MARGIN_TOP>\n| &&
                    |  <T_ELEMENT>\n    <item><TYPE>TEXT</TYPE><TEXT>a &lt; b &amp;amp; c</TEXT><X>12</X></item>\n| &&
                    |    <item/>\n    <item></item>\n  </T_ELEMENT>\n</form>\n|.
    ls_form = zabaputil_cl_util_pdf_form=>parse( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    cl_abap_unit_assert=>assert_initial( ls_form-header ).
    cl_abap_unit_assert=>assert_equals( exp = `-7.50` act = |{ ls_form-margin_top }| ).
    " what the text does not name is initial - not the 20 mm of a new form
    cl_abap_unit_assert=>assert_initial( ls_form-margin_left ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_form-t_element ) ).
    temp225 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp224>.
    sy-tabix = temp225.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a < b &amp; c` act = <temp224>-text ).
    temp227 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp226>.
    sy-tabix = temp227.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 12 act = <temp226>-x ).
    temp229 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 3 ASSIGNING <temp228>.
    sy-tabix = temp229.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp228> ).
    " a negative number is written with its sign in front, and read again
    temp64 = boolc( zabaputil_cl_util_pdf_form=>stringify( ls_form ) CS `<MARGIN_TOP>-7.50</MARGIN_TOP>` ).
    cl_abap_unit_assert=>assert_true(
        temp64 ).
  ENDMETHOD.

  METHOD text_that_is_none.
    DATA temp230 TYPE string_table.
    DATA lt_text LIKE temp230.
    DATA lv_text LIKE LINE OF lt_text.
    " no text is a form to start on
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>new_form( )
                                        act = zabaputil_cl_util_pdf_form=>parse( `` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>new_form( )
                                        act = zabaputil_cl_util_pdf_form=>parse( `   ` ) ).
    " no XML, another document, one that ends too early, a tag left open,
    " a text where a number belongs
    CLEAR temp230.
    INSERT `this is no form` INTO TABLE temp230.
    INSERT `<asx:abap><FORMAT>A4</FORMAT></asx:abap>` INTO TABLE temp230.
    INSERT `<form><FORMAT>A4` INTO TABLE temp230.
    INSERT `<form><FORMAT>A4</FORMAT` INTO TABLE temp230.
    INSERT `<form><T_ELEMENT><item><TYPE>TEXT</TYPE>` INTO TABLE temp230.
    INSERT `<form><MARGIN_LEFT>wide</MARGIN_LEFT></form>` INTO TABLE temp230.
    lt_text = temp230.
    LOOP AT lt_text INTO lv_text.
      TRY.
          zabaputil_cl_util_pdf_form=>parse( lv_text ).
          cl_abap_unit_assert=>fail( lv_text ).
        CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD form_of_a_data_class.
    " the demo carries a form: a delivery note with a table of five columns
    DATA lo_name TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA ls_table TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp56> LIKE LINE OF ls_form-t_element.
    DATA temp57 LIKE sy-tabix.
    DATA li_none TYPE REF TO zabaputil_if_util_pdf_data.
    CREATE OBJECT lo_demo TYPE zabaputil_cl_util_pdf_demo.
    ls_form = zabaputil_cl_util_pdf_form=>form_of( lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_context=>rtti_get_ref_type_name( lo_name )
                                        act = ls_form-data_class ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ls_form-format ).
    cl_abap_unit_assert=>assert_equals( exp = 11 act = lines( ls_form-t_element ) ).
    temp57 = sy-tabix.
    READ TABLE ls_form-t_element WITH KEY type = zabaputil_cl_util_pdf_form=>cs_type-table ASSIGNING <temp56>.
    sy-tabix = temp57.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp56>.
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = ls_table-source ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( ls_table-t_column ) ).
    " what the class returns is what stringify( ) writes of it
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>parse( lo_demo->zabaputil_if_util_pdf_data~get( ) )
                                        act = zabaputil_cl_util_pdf_form=>parse(
                                                  zabaputil_cl_util_pdf_form=>stringify(
                                                      zabaputil_cl_util_pdf_form=>parse(
                                                          lo_demo->zabaputil_if_util_pdf_data~get( ) ) ) ) ).

    TRY.
        zabaputil_cl_util_pdf_form=>form_of( li_none ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD print_a_data_class.
    " one object is the whole form: its attributes and its layout
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA lv_file TYPE xstring.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    CREATE OBJECT lo_demo TYPE zabaputil_cl_util_pdf_demo.
    lo_demo->vbeln = `80004711`.
    lv_file = zabaputil_cl_util_pdf_form=>print( lo_demo ).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = |{ lv_file(5) }| ).
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = zabaputil_cl_util_pdf_form=>form_of( lo_demo )
                                                 data = lo_demo ).
    " the header line of the page and the headline
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Delivery note 80004711` ) ).
  ENDMETHOD.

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

  METHOD pdfua_needs.
        DATA lx_error TYPE REF TO zabaputil_cx_util_pdf_error.
        DATA temp65 TYPE xsdboolean.
    DATA lv_file TYPE xstring.
    DATA lv_hex TYPE string.
    DATA temp66 TYPE xsdboolean.
    DATA temp67 TYPE xsdboolean.
    " a title and a language, and the one font that is embedded
    ms_form-pdfua = abap_true.
    ms_form-fallback_font = font_format_4( ).
    ms_form-language = `en`.
    TRY.
        zabaputil_cl_util_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no title` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    ms_form-title = `AB`.
    CLEAR ms_form-language.
    TRY.
        zabaputil_cl_util_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no language` ).
      CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
    ENDTRY.
    ms_form-language = `en`.
    CLEAR ms_form-fallback_font.
    TRY.
        zabaputil_cl_util_pdf_form=>build( ms_form ).
        cl_abap_unit_assert=>fail( `no font` ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        temp65 = boolc( lx_error->get_text( ) CS `PDF/UA: the form needs a fallback_font` ).
        cl_abap_unit_assert=>assert_true( temp65 ).
    ENDTRY.
    " a language alone is the language of the file
    CLEAR ms_form-pdfua.
    lv_file = zabaputil_cl_util_pdf_form=>render( ms_form ).
    lv_hex = lv_file.
    temp66 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Lang <656E>` ) ).
    cl_abap_unit_assert=>assert_true( temp66 ).
    temp67 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/StructTreeRoot` ) ).
    cl_abap_unit_assert=>assert_false( temp67 ).
  ENDMETHOD.

  METHOD pdfua_structure.
    DATA temp232 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp233 LIKE LINE OF temp232.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA temp234 TYPE string_table.
    DATA lt_tag LIKE temp234.
    DATA lv_tag LIKE LINE OF lt_tag.
    DATA lv_content TYPE string.
    DATA temp68 TYPE xsdboolean.
    DATA temp69 TYPE xsdboolean.
    DATA lv_hex TYPE string.
    DATA temp70 TYPE xsdboolean.
    DATA temp71 TYPE xsdboolean.
    " a heading where the text has a bookmark, paragraphs, and what stands
    " at a fixed place before the flow; what is on every page is not read
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    ms_form-footer = `B`.
    CLEAR temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp233-text = `A`.
    temp233-bookmark = 2.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp233-text = `B`.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-line.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp233-fixed = abap_true.
    temp233-x = 100.
    temp233-y = 10.
    temp233-text = `AB`.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp233-fixed = abap_true.
    temp233-every_page = abap_true.
    temp233-x = 100.
    temp233-y = 280.
    temp233-text = `BA`.
    INSERT temp233 INTO TABLE temp232.
    CLEAR temp233.
    temp233-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    temp233-fixed = abap_true.
    temp233-x = 10.
    temp233-y = 10.
    temp233-w = 10.
    temp233-h = 10.
    INSERT temp233 INTO TABLE temp232.
    ms_form-t_element = temp232.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    CLEAR temp234.
    INSERT `Document` INTO TABLE temp234.
    INSERT `Div` INTO TABLE temp234.
    INSERT `H2` INTO TABLE temp234.
    INSERT `P` INTO TABLE temp234.
    INSERT `P` INTO TABLE temp234.
    lt_tag = temp234.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 6 ) ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_content
                                                     sub = ` BDC` ) ).
    temp68 = boolc( lv_content CS `/H2 << /MCID 0 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp68 ).
    temp69 = boolc( lv_content CS `/P << /MCID 2 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp69 ).

    " the file: the fixed text is below the Div, which is read first
    lv_hex = lo_pdf->render( ).
    temp70 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `<pdfuaid:part>1</pdfuaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( temp70 ).
    temp71 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Type /StructElem /S /Div /P ` ) ).
    cl_abap_unit_assert=>assert_true( temp71 ).
  ENDMETHOD.

  METHOD pdfua_absolute.
    DATA lv_long TYPE string.
    DATA temp236 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp237 LIKE LINE OF temp236.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA temp72 TYPE xsdboolean.
    DATA temp73 TYPE xsdboolean.
    " an absolute form is read from the top down; a text that grows over
    " the page is one paragraph on both
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    ms_form-absolute = abap_true.
    lv_long = ``.
    DO 80 TIMES.
      lv_long = |{ lv_long }AB\n|.
    ENDDO.
    CLEAR temp236.
    CLEAR temp237.
    temp237-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp237-x = 20.
    temp237-y = 40.
    temp237-w = 100.
    temp237-h = 10.
    temp237-text = lv_long.
    INSERT temp237 INTO TABLE temp236.
    CLEAR temp237.
    temp237-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp237-x = 20.
    temp237-y = 20.
    temp237-text = `A`.
    temp237-bookmark = 1.
    INSERT temp237 INTO TABLE temp236.
    ms_form-t_element = temp236.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    lo_struct = lo_pdf->structure( ).
    cl_abap_unit_assert=>assert_equals( exp = `H1` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 4 ) ).
    temp72 = boolc( lo_pdf->page( 1 )->content( ) CS `/P << /MCID 1 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp72 ).
    temp73 = boolc( lo_pdf->page( 2 )->content( ) CS `/P << /MCID 0 >> BDC` ).
    cl_abap_unit_assert=>assert_true( temp73 ).
  ENDMETHOD.

  METHOD pdfua_figures.
    DATA temp238 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp239 LIKE LINE OF temp238.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lv_hex TYPE string.
    DATA temp58 TYPE string_table.
    DATA temp240 LIKE temp58.
    DATA lv_alt LIKE LINE OF temp240.
      DATA temp74 TYPE xsdboolean.
    " an image is a figure when the form says what it shows, a barcode
    " always: it is read as what it encodes, or as the form says
    ms_form-pdfua = abap_true.
    ms_form-title = `AB`.
    ms_form-language = `en`.
    ms_form-fallback_font = font_format_4( ).
    CLEAR temp238.
    CLEAR temp239.
    temp239-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp239-image = image_rgb( ).
    temp239-alt = `The logo`.
    INSERT temp239 INTO TABLE temp238.
    CLEAR temp239.
    temp239-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp239-image = image_rgb( ).
    INSERT temp239 INTO TABLE temp238.
    CLEAR temp239.
    temp239-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp239-text = `4711`.
    INSERT temp239 INTO TABLE temp238.
    CLEAR temp239.
    temp239-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp239-fixed = abap_true.
    temp239-x = 100.
    temp239-y = 100.
    temp239-text = `4711`.
    temp239-alt = `Order number`.
    INSERT temp239 INTO TABLE temp238.
    ms_form-t_element = temp238.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lo_struct = lo_pdf->structure( ).
    " the Div of the fixed barcode, the image, the barcode of the flow, the fixed one
    cl_abap_unit_assert=>assert_equals( exp = `Div` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 3 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 4 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Figure` act = lo_struct->tag( 5 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 6 ) ).
    lv_hex = lo_pdf->render( ).
    CLEAR temp58.
    INSERT `The logo` INTO TABLE temp58.
    INSERT `Barcode 4711` INTO TABLE temp58.
    INSERT `Order number` INTO TABLE temp58.
    temp240 = temp58.
    LOOP AT temp240 INTO lv_alt.
      temp74 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( |/Alt <{ zabaputil_cl_util_pdf_writer=>hex_utf16( lv_alt ) }>| ) ).
      cl_abap_unit_assert=>assert_true(
          act = temp74
          msg = lv_alt ).
    ENDLOOP.
  ENDMETHOD.

  METHOD pdfua_as_text.
    DATA temp241 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp242 LIKE LINE OF temp241.
    DATA lv_text TYPE string.
    DATA temp75 TYPE xsdboolean.
    DATA temp76 TYPE xsdboolean.
    " what makes a form tagged is in its text
    ms_form-pdfua = abap_true.
    ms_form-language = `de-DE`.
    CLEAR temp241.
    temp242-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp242-alt = `Logo`.
    INSERT temp242 INTO TABLE temp241.
    ms_form-t_element = temp241.
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    temp75 = boolc( lv_text CS `<PDFUA>X</PDFUA><LANGUAGE>de-DE</LANGUAGE>` ).
    cl_abap_unit_assert=>assert_true( temp75 ).
    temp76 = boolc( lv_text CS `<ALT>Logo</ALT>` ).
    cl_abap_unit_assert=>assert_true( temp76 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD translate_texts.
    DATA temp243 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp244 LIKE LINE OF temp243.
    DATA temp60 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp61 LIKE LINE OF temp60.
    DATA temp245 TYPE zabaputil_cl_util_pdf_form=>ty_t_translation.
    DATA temp246 LIKE LINE OF temp245.
    DATA ls_german TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp247> LIKE LINE OF ls_german-t_element.
    DATA temp248 LIKE sy-tabix.
    FIELD-SYMBOLS <temp249> LIKE LINE OF ls_german-t_element.
    DATA temp250 LIKE sy-tabix.
    FIELD-SYMBOLS <temp251> LIKE LINE OF ls_german-t_element.
    DATA temp252 LIKE sy-tabix.
    FIELD-SYMBOLS <temp253> LIKE LINE OF ls_german-t_element.
    DATA temp254 LIKE sy-tabix.
    FIELD-SYMBOLS <temp255> LIKE LINE OF ls_german-t_element.
    DATA temp256 LIKE sy-tabix.
    FIELD-SYMBOLS <temp62> LIKE LINE OF <temp255>-t_column.
    DATA temp63 LIKE sy-tabix.
    FIELD-SYMBOLS <temp257> LIKE LINE OF ls_german-t_element.
    DATA temp258 LIKE sy-tabix.
    FIELD-SYMBOLS <temp64> LIKE LINE OF <temp257>-t_column.
    DATA temp65 LIKE sy-tabix.
    DATA ls_french TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp259> LIKE LINE OF ls_french-t_element.
    DATA temp260 LIKE sy-tabix.
    FIELD-SYMBOLS <temp261> LIKE LINE OF ls_french-t_element.
    DATA temp262 LIKE sy-tabix.
    " every text that has a translation is replaced, with its placeholders;
    " the others stay, and so does what a barcode encodes
    ms_form-title = `Delivery note`.
    ms_form-header = `Delivery note {NUMBER}`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-left = `Page {page}`.
    ms_form-footer_first-right = `Thank you`.
    CLEAR temp243.
    CLEAR temp244.
    temp244-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp244-text = `Dear {NAME}`.
    INSERT temp244 INTO TABLE temp243.
    CLEAR temp244.
    temp244-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp244-text = `Unknown`.
    INSERT temp244 INTO TABLE temp243.
    CLEAR temp244.
    temp244-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp244-text = `Thank you`.
    temp244-alt = `Thank you`.
    INSERT temp244 INTO TABLE temp243.
    CLEAR temp244.
    temp244-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp244-source = `T_ITEMS`.
    CLEAR temp60.
    temp61-name = `POS`.
    temp61-title = `Item`.
    INSERT temp61 INTO TABLE temp60.
    temp61-name = `TEXT`.
    temp61-title = `Text`.
    INSERT temp61 INTO TABLE temp60.
    temp244-t_column = temp60.
    INSERT temp244 INTO TABLE temp243.
    ms_form-t_element = temp243.
    CLEAR temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Delivery note`.
    temp246-translation = `Lieferschein`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Delivery note {NUMBER}`.
    temp246-translation = `Lieferschein {NUMBER}`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Page {page}`.
    temp246-translation = `Seite {page}`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Thank you`.
    temp246-translation = `Danke`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Dear {NAME}`.
    temp246-translation = `Hallo {NAME}`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Item`.
    temp246-translation = `Pos.`.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-text = `Text`.
    temp246-translation = ``.
    INSERT temp246 INTO TABLE temp245.
    CLEAR temp246.
    temp246-language = `de`.
    temp246-language = `fr`.
    temp246-text = `Dear {NAME}`.
    temp246-translation = `Bonjour {NAME}`.
    INSERT temp246 INTO TABLE temp245.
    ms_form-t_translation = temp245.
    ls_german = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                               language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = `de` act = ls_german-language ).
    cl_abap_unit_assert=>assert_equals( exp = `Lieferschein` act = ls_german-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Lieferschein {NUMBER}` act = ls_german-header ).
    cl_abap_unit_assert=>assert_equals( exp = `Seite {page}` act = ls_german-footer ).
    cl_abap_unit_assert=>assert_equals( exp = `Seite {page}` act = ls_german-header_area-left ).
    cl_abap_unit_assert=>assert_equals( exp = `Danke` act = ls_german-footer_first-right ).
    temp248 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 1 ASSIGNING <temp247>.
    sy-tabix = temp248.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Hallo {NAME}` act = <temp247>-text ).
    temp250 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 2 ASSIGNING <temp249>.
    sy-tabix = temp250.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Unknown` act = <temp249>-text ).
    temp252 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 3 ASSIGNING <temp251>.
    sy-tabix = temp252.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Thank you` act = <temp251>-text ).
    temp254 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 3 ASSIGNING <temp253>.
    sy-tabix = temp254.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Danke` act = <temp253>-alt ).
    temp256 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 4 ASSIGNING <temp255>.
    sy-tabix = temp256.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp63 = sy-tabix.
    READ TABLE <temp255>-t_column INDEX 1 ASSIGNING <temp62>.
    sy-tabix = temp63.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Pos.` act = <temp62>-title ).
    temp258 = sy-tabix.
    READ TABLE ls_german-t_element INDEX 4 ASSIGNING <temp257>.
    sy-tabix = temp258.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp65 = sy-tabix.
    READ TABLE <temp257>-t_column INDEX 2 ASSIGNING <temp64>.
    sy-tabix = temp65.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Text` act = <temp64>-title ).
    " the translations stay with the form: it can be translated again
    ls_french = zabaputil_cl_util_pdf_form=>to_language( val      = ls_german
                                                               language = `fr` ).
    temp260 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp259>.
    sy-tabix = temp260.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Hallo {NAME}` act = <temp259>-text ).
    ls_french = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                         language = `fr` ).
    temp262 = sy-tabix.
    READ TABLE ls_french-t_element INDEX 1 ASSIGNING <temp261>.
    sy-tabix = temp262.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Bonjour {NAME}` act = <temp261>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Delivery note` act = ls_french-title ).
  ENDMETHOD.

  METHOD translate_language.
    " not case-sensitive; a region without translations of its own takes
    " those of its language; without a language the form is the form
    DATA temp263 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp264 LIKE LINE OF temp263.
    DATA temp265 TYPE zabaputil_cl_util_pdf_form=>ty_t_translation.
    DATA temp266 LIKE LINE OF temp265.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp267> LIKE LINE OF ls_form-t_element.
    DATA temp268 LIKE sy-tabix.
    FIELD-SYMBOLS <temp269> LIKE LINE OF ls_form-t_element.
    DATA temp270 LIKE sy-tabix.
    FIELD-SYMBOLS <temp271> LIKE LINE OF ls_form-t_element.
    DATA temp272 LIKE sy-tabix.
    CLEAR temp263.
    temp264-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp264-text = `Colour`.
    INSERT temp264 INTO TABLE temp263.
    ms_form-t_element = temp263.
    CLEAR temp265.
    temp266-language = `de`.
    temp266-text = `Colour`.
    temp266-translation = `Farbe`.
    INSERT temp266 INTO TABLE temp265.
    temp266-language = `en-US`.
    temp266-text = `Colour`.
    temp266-translation = `Color`.
    INSERT temp266 INTO TABLE temp265.
    ms_form-t_translation = temp265.
    ls_form = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                             language = `DE-at` ).
    temp268 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp267>.
    sy-tabix = temp268.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Farbe` act = <temp267>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `DE-at` act = ls_form-language ).
    ls_form = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                       language = `en-us` ).
    temp270 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp269>.
    sy-tabix = temp270.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Color` act = <temp269>-text ).
    " en has none: en-US is no fallback for it
    ls_form = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                       language = `en` ).
    temp272 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp271>.
    sy-tabix = temp272.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Colour` act = <temp271>-text ).
    cl_abap_unit_assert=>assert_equals( exp = `en` act = ls_form-language ).
    ms_form-language = `en-GB`.
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                                                       language = `` ) ).
  ENDMETHOD.

  METHOD translate_sums.
    " the texts of the sums: the form's, or the ones a table prints
    " without being told - those stay empty when they have no translation
    DATA temp273 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp274 LIKE LINE OF temp273.
    DATA temp66 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp67 LIKE LINE OF temp66.
    DATA temp5 TYPE string_table.
    DATA temp275 TYPE zabaputil_cl_util_pdf_form=>ty_t_translation.
    DATA temp276 LIKE LINE OF temp275.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp277> LIKE LINE OF ls_form-t_element.
    DATA temp278 LIKE sy-tabix.
    FIELD-SYMBOLS <temp279> LIKE LINE OF ls_form-t_element.
    DATA temp280 LIKE sy-tabix.
    FIELD-SYMBOLS <temp281> LIKE LINE OF ls_form-t_element.
    DATA temp282 LIKE sy-tabix.
    FIELD-SYMBOLS <temp283> LIKE LINE OF ls_form-t_element.
    DATA temp284 LIKE sy-tabix.
    DATA temp285 TYPE string_table.
    CLEAR temp273.
    temp274-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp274-source = `T_ITEMS`.
    CLEAR temp66.
    temp67-name = `TEXT`.
    INSERT temp67 INTO TABLE temp66.
    temp67-name = `POS`.
    INSERT temp67 INTO TABLE temp66.
    temp274-t_column = temp66.
    CLEAR temp274-options.
    CLEAR temp5.
    INSERT `POS` INTO TABLE temp5.
    temp274-options-t_sum = temp5.
    temp274-options-carry = abap_true.
    temp274-options-carry_text = `To the next page`.
    INSERT temp274 INTO TABLE temp273.
    ms_form-t_element = temp273.
    CLEAR temp275.
    temp276-language = `de`.
    temp276-text = `Total`.
    temp276-translation = `Summe`.
    INSERT temp276 INTO TABLE temp275.
    temp276-text = `To the next page`.
    temp276-translation = `Uebertrag`.
    INSERT temp276 INTO TABLE temp275.
    ms_form-t_translation = temp275.
    ls_form = zabaputil_cl_util_pdf_form=>to_language( val      = ms_form
                                                             language = `de` ).
    temp278 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp277>.
    sy-tabix = temp278.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Summe` act = <temp277>-options-total_text ).
    temp280 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp279>.
    sy-tabix = temp280.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Uebertrag` act = <temp279>-options-carry_text ).
    temp282 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp281>.
    sy-tabix = temp282.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp281>-options-brought_text ).
    temp284 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp283>.
    sy-tabix = temp284.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp283>-options-subtotal_text ).
    " what a translator is given: the texts that are printed
    CLEAR temp285.
    INSERT `Total` INTO TABLE temp285.
    INSERT `To the next page` INTO TABLE temp285.
    INSERT `Brought forward` INTO TABLE temp285.
    cl_abap_unit_assert=>assert_equals(
        exp = temp285
        act = zabaputil_cl_util_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_lists_texts.
    DATA temp287 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp288 LIKE LINE OF temp287.
    DATA temp68 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp69 LIKE LINE OF temp68.
    DATA temp289 TYPE string_table.
    " each text once, in the order of the form; no barcode, nothing empty
    ms_form-title = `Note`.
    ms_form-footer = `Page {page}`.
    ms_form-header_area-right = `Note`.
    CLEAR temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp288-text = `Hello`.
    INSERT temp288 INTO TABLE temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-line.
    INSERT temp288 INTO TABLE temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    temp288-text = `4711`.
    INSERT temp288 INTO TABLE temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp288-alt = `The logo`.
    INSERT temp288 INTO TABLE temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    CLEAR temp68.
    CLEAR temp69.
    temp69-name = `POS`.
    temp69-title = `Item`.
    INSERT temp69 INTO TABLE temp68.
    CLEAR temp69.
    temp69-name = `TEXT`.
    INSERT temp69 INTO TABLE temp68.
    temp288-t_column = temp68.
    INSERT temp288 INTO TABLE temp287.
    CLEAR temp288.
    temp288-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp288-text = `Hello`.
    INSERT temp288 INTO TABLE temp287.
    ms_form-t_element = temp287.
    CLEAR temp289.
    INSERT `Note` INTO TABLE temp289.
    INSERT `Page {page}` INTO TABLE temp289.
    INSERT `Hello` INTO TABLE temp289.
    INSERT `The logo` INTO TABLE temp289.
    INSERT `Item` INTO TABLE temp289.
    cl_abap_unit_assert=>assert_equals(
        exp = temp289
        act = zabaputil_cl_util_pdf_form=>texts( ms_form ) ).
  ENDMETHOD.

  METHOD translate_printed.
    DATA temp291 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp292 LIKE LINE OF temp291.
    DATA temp293 TYPE zabaputil_cl_util_pdf_form=>ty_t_translation.
    DATA temp294 LIKE LINE OF temp293.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_hex TYPE string.
    DATA temp77 TYPE xsdboolean.
    DATA temp78 TYPE xsdboolean.
    DATA lo_demo TYPE REF TO zabaputil_cl_util_pdf_demo.
    DATA temp79 TYPE xsdboolean.
    " asked for a language, a form is printed in it and says so
    ms_form-language = `en`.
    CLEAR temp291.
    temp292-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp292-text = `Dear {NAME}`.
    INSERT temp292 INTO TABLE temp291.
    ms_form-t_element = temp291.
    CLEAR temp293.
    temp294-language = `de`.
    temp294-text = `Dear {NAME}`.
    temp294-translation = `Hallo {NAME}`.
    INSERT temp294 INTO TABLE temp293.
    ms_form-t_translation = temp293.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val      = ms_form
                                                 data     = ms_data
                                                 language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Hallo Ada` ) ).
    " without data: the placeholders, translated
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val      = ms_form
                                           language = `de` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `Hallo {NAME}` ) ).
    lv_hex = zabaputil_cl_util_pdf_form=>render( val      = ms_form
                                            data     = ms_data
                                            language = `de` ).
    temp77 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Lang <6465>` ) ).
    cl_abap_unit_assert=>assert_true( temp77 ).
    lv_hex = zabaputil_cl_util_pdf_form=>render( val  = ms_form
                                            data = ms_data ).
    temp78 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Lang <656E>` ) ).
    cl_abap_unit_assert=>assert_true( temp78 ).
    " a data class: its form, in the language asked for - it has none
    " in French, and is printed as it is
    CREATE OBJECT lo_demo TYPE zabaputil_cl_util_pdf_demo.
    lv_hex = zabaputil_cl_util_pdf_form=>print( data     = lo_demo
                                           language = `fr` ).
    temp79 = boolc( lv_hex CS zabaputil_cl_util_pdf_writer=>hex( `/Lang <6672>` ) ).
    cl_abap_unit_assert=>assert_true( temp79 ).
  ENDMETHOD.

  METHOD translate_as_text.
    " the translations are part of the text of a form
    DATA temp295 TYPE zabaputil_cl_util_pdf_form=>ty_t_translation.
    DATA temp296 LIKE LINE OF temp295.
    DATA lv_text TYPE string.
    DATA temp80 TYPE xsdboolean.
    CLEAR temp295.
    temp296-language = `de`.
    temp296-text = |Dear \{NAME\},\nthank you|.
    temp296-translation = |Hallo \{NAME\},\ndanke|.
    INSERT temp296 INTO TABLE temp295.
    ms_form-t_translation = temp295.
    lv_text = zabaputil_cl_util_pdf_form=>stringify( ms_form ).
    temp80 = boolc( lv_text CS `<T_TRANSLATION><item><LANGUAGE>de</LANGUAGE><TEXT>Dear {NAME},&#10;thank you</TEXT>` && `<TRANSLATION>Hallo {NAME},&#10;danke</TRANSLATION></item></T_TRANSLATION>` ).
    cl_abap_unit_assert=>assert_true( temp80 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( lv_text ) ).
  ENDMETHOD.

  METHOD html_element.
    " an element that is HTML: flowed where it stands, in the font and
    " the size of the element; what follows goes on below it
    DATA temp297 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp298 LIKE LINE OF temp297.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabaputil_if_util_pdf_font.
    DATA temp81 TYPE xsdboolean.
    DATA temp82 TYPE xsdboolean.
    DATA temp83 TYPE xsdboolean.
    DATA lv_holder TYPE string.
    DATA temp84 TYPE xsdboolean.
    DATA temp299 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp300 LIKE LINE OF temp299.
    DATA lt_unknown TYPE zabaputil_cl_util_pdf_form=>ty_t_unknown.
    CLEAR temp297.
    CLEAR temp298.
    temp298-type = zabaputil_cl_util_pdf_form=>cs_type-html.
    temp298-text = `<p>No. <b>{NUMBER}</b></p><ul><li>{HEAD-CITY}</li></ul>`.
    temp298-font = `Courier`.
    temp298-size = 10.
    INSERT temp298 INTO TABLE temp297.
    CLEAR temp298.
    temp298-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp298-text = `after`.
    INSERT temp298 INTO TABLE temp297.
    ms_form-t_element = temp297.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    temp81 = boolc( lv_content CS |{ lo_courier->encode( `No. ` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp81 ).
    temp82 = boolc( lv_content CS |{ lo_courier->encode( `4711` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp82 ).
    temp83 = boolc( lv_content CS |{ lo_courier->encode( `Bonn` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp83 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = shown( pdf  = lo_pdf
                                                     page = 1
                                                     text = `after` ) ).
    " without data the placeholders are printed
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lv_holder = `{NUMBER}`.
    temp84 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_courier->encode( lv_holder ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp84 ).
    " a name the data does not have is reported
    CLEAR temp299.
    temp300-type = zabaputil_cl_util_pdf_form=>cs_type-html.
    temp300-text = `<p>{NOPE}</p>`.
    INSERT temp300 INTO TABLE temp299.
    ms_form-t_element = temp299.
    lt_unknown = zabaputil_cl_util_pdf_form=>check( val  = ms_form
                                                     data = ms_data ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_unknown ) ).
  ENDMETHOD.

  METHOD html_values_are_text.
    DATA temp301 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp302 LIKE LINE OF temp301.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA temp85 TYPE xsdboolean.
    " a value is text, whatever is in it: no tag, no entity
    ms_data-name = `<b>A&amp;B</b>`.
    CLEAR temp301.
    temp302-type = zabaputil_cl_util_pdf_form=>cs_type-html.
    temp302-text = `<p title="{NAME}">x {NAME} &amp; y</p>`.
    temp302-font = `Courier`.
    INSERT temp302 INTO TABLE temp301.
    ms_form-t_element = temp301.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    temp85 = boolc( lo_pdf->page( 1 )->content( ) CS |{ lo_pdf->font( `Courier` )->encode( `x <b>A&amp;B</b> & y` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp85 ).
  ENDMETHOD.

  METHOD right_to_left_form.
    DATA temp303 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp304 LIKE LINE OF temp303.
    DATA temp70 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp71 LIKE LINE OF temp70.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabaputil_if_util_pdf_font.
    DATA temp86 TYPE xsdboolean.
    DATA temp87 TYPE xsdboolean.
    DATA temp88 TYPE xsdboolean.
    DATA temp89 TYPE xsdboolean.
    DATA temp90 TYPE xsdboolean.
    DATA temp91 TYPE xsdboolean.
    " a form from right to left: its tables are mirrored, a text without
    " an alignment ends at the right margin - 170 mm are 481.89 points
    ms_form-rtl = abap_true.
    CLEAR temp303.
    CLEAR temp304.
    temp304-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp304-text = `ab`.
    temp304-font = `Courier`.
    INSERT temp304 INTO TABLE temp303.
    CLEAR temp304.
    temp304-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp304-text = `cd`.
    temp304-font = `Courier`.
    temp304-align = `L`.
    INSERT temp304 INTO TABLE temp303.
    CLEAR temp304.
    temp304-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp304-source = `T_ITEMS`.
    temp304-font = `Courier`.
    CLEAR temp70.
    temp71-name = `POS`.
    temp71-width = 20.
    INSERT temp71 INTO TABLE temp70.
    temp71-name = `TEXT`.
    temp71-width = 30.
    INSERT temp71 INTO TABLE temp70.
    temp304-t_column = temp70.
    INSERT temp304 INTO TABLE temp303.
    ms_form-t_element = temp303.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ms_form
                                                 data = ms_data ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    " the right margin is at 538.587: `ab` is 12 wide and ends there, `cd`
    " starts at the left margin
    temp86 = boolc( lv_content CS |Tf 526.587 776.587 Td { lo_courier->encode( `ab` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp86 ).
    temp87 = boolc( lv_content CS |Tf 56.693 764.087 Td { lo_courier->encode( `cd` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp87 ).
    " the first column, 20 mm wide, is the one at the right margin; its
    " cells end three points before their right edge
    temp88 = boolc( lv_content CS `481.894 741.697 56.693 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp88 ).
    temp89 = boolc( lv_content CS `396.855 741.697 85.039 18.5 re S` ).
    cl_abap_unit_assert=>assert_true( temp89 ).
    temp90 = boolc( lv_content CS |Tf 523.587 748.587 Td { lo_courier->encode( `10` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp90 ).
    " it is part of the text of the form
    temp91 = boolc( zabaputil_cl_util_pdf_form=>stringify( ms_form ) CS `<RTL>X</RTL>` ).
    cl_abap_unit_assert=>assert_true( temp91 ).
    cl_abap_unit_assert=>assert_equals( exp = ms_form
                                        act = zabaputil_cl_util_pdf_form=>parse( zabaputil_cl_util_pdf_form=>stringify( ms_form ) ) ).
  ENDMETHOD.

  METHOD html_in_an_absolute_form.
    DATA temp305 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp306 LIKE LINE OF temp305.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA lo_courier TYPE REF TO zabaputil_if_util_pdf_font.
    DATA temp92 TYPE xsdboolean.
    DATA temp93 TYPE xsdboolean.
    DATA temp94 TYPE xsdboolean.
    DATA temp95 TYPE xsdboolean.
    " on a canvas the HTML flows from its y on between x and x + w, as
    " long as it is; what stood below it follows where it ends
    ms_form-absolute = abap_true.
    CLEAR temp305.
    CLEAR temp306.
    temp306-type = zabaputil_cl_util_pdf_form=>cs_type-html.
    temp306-x = 30.
    temp306-y = 50.
    temp306-w = 20.
    temp306-h = 5.
    temp306-text = `<p>aaaa bbbb cccc</p><p>dd</p>`.
    temp306-font = `Courier`.
    INSERT temp306 INTO TABLE temp305.
    CLEAR temp306.
    temp306-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp306-x = 30.
    temp306-y = 60.
    temp306-text = `below`.
    temp306-font = `Courier`.
    INSERT temp306 INTO TABLE temp305.
    ms_form-t_element = temp305.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( ms_form ).
    lv_content = lo_pdf->page( 1 )->content( ).
    lo_courier = lo_pdf->font( `Courier` ).
    " 30 mm are 85.039 points; 20 mm take nine characters of Courier, so
    " the third word starts a line
    temp92 = boolc( lv_content CS |Tf 85.039 691.548 Td { lo_courier->encode( `aaaa bbbb` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp92 ).
    temp93 = boolc( lv_content CS |Tf 85.039 679.048 Td { lo_courier->encode( `cccc` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp93 ).
    temp94 = boolc( lv_content CS |Tf 85.039 661.548 Td { lo_courier->encode( `dd` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp94 ).
    " the HTML was drawn 5 mm high and needs more: the text that stood 5 mm
    " below it follows where the HTML ends
    temp95 = boolc( lv_content CS |Tf 85.039 637.203 Td { lo_courier->encode( `below` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp95 ).
  ENDMETHOD.

ENDCLASS.
