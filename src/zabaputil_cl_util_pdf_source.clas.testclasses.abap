CLASS ltcl_source DEFINITION DEFERRED.
CLASS zabaputil_cl_util_pdf_source DEFINITION LOCAL FRIENDS ltcl_source.

CLASS ltcl_source DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    "! a class as somebody pastes it: comments, chains, types of its own
    DATA mv_class TYPE string.

    METHODS setup.

    METHODS name_of_the_class      FOR TESTING.
    METHODS fields_of_the_class    FOR TESTING.
    METHODS fields_declared_oddly  FOR TESTING.
    METHODS text_of_a_class        FOR TESTING.
    METHODS text_of_a_method       FOR TESTING.
    METHODS text_as_it_is          FOR TESTING.
    METHODS method_of_a_text       FOR TESTING.
    METHODS method_in_statements   FOR TESTING.
    METHODS class_with_another_form FOR TESTING.
    METHODS class_without_the_method FOR TESTING.
    METHODS class_without_a_body   FOR TESTING.
    METHODS class_of_a_form        FOR TESTING.
    METHODS class_of_an_empty_form FOR TESTING.
    METHODS definition_and_the_rest FOR TESTING.
    METHODS interface_of_a_form    FOR TESTING.
    METHODS sample_data_of_a_source FOR TESTING.
    METHODS sample_data_that_is_none FOR TESTING.
    METHODS sample_data_step_by_step FOR TESTING.
    METHODS call_of_a_class        FOR TESTING.
    METHODS call_for_702           FOR TESTING.
    METHODS numeric_text_length    FOR TESTING.
    METHODS check_a_good_class     FOR TESTING.
    METHODS check_finds_problems   FOR TESTING.
    METHODS type_of_the_dictionary FOR TESTING.

ENDCLASS.

CLASS ltcl_source IMPLEMENTATION.

  METHOD setup.
    mv_class =
      |CLASS zcl_my_note DEFINITION PUBLIC FINAL CREATE PUBLIC.\n| &&
      |\n| &&
      |  PUBLIC SECTION.\n| &&
      |\n| &&
      |    " a delivery note. With a period, and a `backquote` in the comment.\n| &&
      |    INTERFACES zmy_if_pdf_data.\n| &&
      |\n| &&
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_address,\n| &&
      |        street TYPE string,\n| &&
      |        city   TYPE string,\n| &&
      |      END OF ty_s_address.\n| &&
      |    TYPES:\n| &&
      |      BEGIN OF ty_s_item,\n| &&
      |        posnr TYPE i,\n| &&
      |        arktx TYPE string,\n| &&
      |        lfimg TYPE p LENGTH 8 DECIMALS 2,\n| &&
      |      END OF ty_s_item.\n| &&
      |    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.\n| &&
      |\n| &&
      |    CONSTANTS c_kind TYPE string VALUE `NOTE.`.\n| &&
      |    CLASS-DATA gv_count TYPE i.\n| &&
      |* a comment line. DATA not_this TYPE i.\n| &&
      |    DATA vbeln   TYPE vbak-vbeln. " the number\n| &&
      |    DATA name    TYPE string.\n| &&
      |    DATA address TYPE ty_s_address.\n| &&
      |    DATA t_items TYPE ty_t_item.\n| &&
      |\n| &&
      |    METHODS read IMPORTING vbeln TYPE clike.\n| &&
      |\n| &&
      |  PRIVATE SECTION.\n| &&
      |    DATA secret TYPE string.\n| &&
      |\n| &&
      |ENDCLASS.\n| &&
      |\n| &&
      |CLASS zcl_my_note IMPLEMENTATION.\n| &&
      |\n| &&
      |  METHOD read.\n| &&
      |    me->vbeln = vbeln.\n| &&
      |  ENDMETHOD.\n| &&
      |\n| &&
      |  METHOD zmy_if_pdf_data~get.\n| &&
      |\n| &&
      |    " written by the editor - a `backquote` here must not count\n| &&
      |    result = `<form version="1"><FORMAT>A5</FORMAT><T_ELEMENT><item><TYPE>TEXT</TYPE>` &&\n| &&
      |             `<TEXT>a ```` b</TEXT></item></T_ELEMENT></form>`.\n| &&
      |\n| &&
      |  ENDMETHOD.\n| &&
      |\n| &&
      |ENDCLASS.\n|.
  ENDMETHOD.

  METHOD name_of_the_class.
    cl_abap_unit_assert=>assert_equals( exp = `ZCL_MY_NOTE` act = zabaputil_cl_util_pdf_source=>class_name( mv_class ) ).
    " a method, a text, nothing: no class
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>class_name( `  METHOD x~get. ENDMETHOD.` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>class_name( `<form></form>` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>class_name( `` ) ).
    " a comment that says DEFINITION in front of the class
    cl_abap_unit_assert=>assert_equals(
        exp = `ZCL_B`
        act = zabaputil_cl_util_pdf_source=>class_name( |" the old DEFINITION was wrong\nclass zcl_b definition public.| ) ).
  ENDMETHOD.

  METHOD fields_of_the_class.
    " the public instance attributes, in the order they are declared: a
    " value, the components of a structure, a table with its columns
    DATA lt_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp1 TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp2 LIKE LINE OF temp1.
    DATA lt_expected LIKE temp1.
    lt_field = zabaputil_cl_util_pdf_source=>fields( mv_class ).
    CLEAR temp1.
    CLEAR temp2.
    temp2-path = `VBELN`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `NAME`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ADDRESS-STREET`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ADDRESS-CITY`.
    temp2-kind = `VALUE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `T_ITEMS`.
    temp2-kind = `TABLE`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `POSNR`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `ARKTX`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-path = `LFIMG`.
    temp2-kind = `COLUMN`.
    temp2-parent = `T_ITEMS`.
    INSERT temp2 INTO TABLE temp1.
    lt_expected = temp1.
    cl_abap_unit_assert=>assert_equals( exp = lt_expected act = lt_field ).
    " no class, no fields
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>fields( `DATA x TYPE i.` ) ).
  ENDMETHOD.

  METHOD fields_declared_oddly.
    " a chain of attributes, a structure and a table declared with the
    " attribute, a structure in a structure, a type that names another, a
    " type of the class written with the class, a length in parentheses,
    " references, a table of a type the source does not know
    DATA lv_class TYPE string.
    DATA temp3 TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp4 LIKE LINE OF temp3.
    DATA lt_expected LIKE temp3.
    lv_class =
      |class zcl_odd definition public.\n  public section.\n| &&
      |    types ty_name type string.\n| &&
      |    types: begin of ty_s_row, a type i, b type ty_name, end of ty_s_row,\n| &&
      |           ty_t_row type sorted table of ty_s_row with unique key a,\n| &&
      |           ty_t_alias type ty_t_row.\n| &&
      |    data: one type ty_name, two(10) type c,\n| &&
      |          begin of head, city type string,\n| &&
      |            begin of geo, lat type f, end of geo,\n| &&
      |          end of head.\n| &&
      |    data t_direct type standard table of zcl_odd=>ty_s_row with default key.\n| &&
      |    data t_alias type ty_t_alias.\n| &&
      |    data t_unknown type table of mara.\n| &&
      |    data t_ddic type ztt_any.\n| &&
      |    data o_ref type ref to object.\n| &&
      |    data t_refs type standard table of ref to object with empty key.\n| &&
      |endclass.\n|.
    CLEAR temp3.
    CLEAR temp4.
    temp4-path = `ONE`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `TWO`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `HEAD-CITY`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `HEAD-GEO-LAT`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_DIRECT`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `A`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_DIRECT`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `B`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_DIRECT`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_ALIAS`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `A`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_ALIAS`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `B`.
    temp4-kind = `COLUMN`.
    temp4-parent = `T_ALIAS`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_UNKNOWN`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_DDIC`.
    temp4-kind = `VALUE`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-path = `T_REFS`.
    temp4-kind = `TABLE`.
    INSERT temp4 INTO TABLE temp3.
    lt_expected = temp3.
    cl_abap_unit_assert=>assert_equals( exp = lt_expected
                                        act = zabaputil_cl_util_pdf_source=>fields( lv_class ) ).
  ENDMETHOD.

  METHOD text_of_a_class.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_form-t_element.
    DATA temp6 LIKE sy-tabix.
    " the literals of get( ) - not those of the rest of the class, not the
    " backquotes of a comment - joined, a doubled backquote one
    cl_abap_unit_assert=>assert_equals(
        exp = '<form version="1"><FORMAT>A5</FORMAT><T_ELEMENT><item><TYPE>TEXT</TYPE><TEXT>a `` b</TEXT></item></T_ELEMENT></form>'
        act = zabaputil_cl_util_pdf_source=>form_text( mv_class ) ).
    " and it is a form
    ls_form = zabaputil_cl_util_pdf_form=>parse( zabaputil_cl_util_pdf_source=>form_text( mv_class ) ).
    cl_abap_unit_assert=>assert_equals( exp = `A5` act = ls_form-format ).
    temp6 = sy-tabix.
    READ TABLE ls_form-t_element INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 'a `` b' act = <temp5>-text ).
  ENDMETHOD.

  METHOD text_of_a_method.
    DATA lv_method TYPE string.
    lv_method = |  METHOD zif_any~get.\n\n    result = `<form>` &&\n             `</form>`.\n\n  ENDMETHOD.\n|.
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>`
                                        act = zabaputil_cl_util_pdf_source=>form_text( lv_method ) ).
    " a method that returns nothing, a class that has no method
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>form_text( |METHOD zif_any~get.\nENDMETHOD.| ) ).
    cl_abap_unit_assert=>assert_initial(
        zabaputil_cl_util_pdf_source=>form_text( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    DATA a TYPE string VALUE `x`.\nENDCLASS.| ) ).
  ENDMETHOD.

  METHOD text_as_it_is.
    cl_abap_unit_assert=>assert_equals( exp = `<form><A>1</A></form>`
                                        act = zabaputil_cl_util_pdf_source=>form_text( `<form><A>1</A></form>` ) ).
    " literals without a method around them
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>`
                                        act = zabaputil_cl_util_pdf_source=>form_text( 'result = `<form>` && `</form>`.' ) ).
  ENDMETHOD.

  METHOD method_of_a_text.
    cl_abap_unit_assert=>assert_equals(
        exp = |  METHOD zif_any~get.\n\n    result = `<form>a ``b``</form>`.\n\n  ENDMETHOD.\n|
        act = zabaputil_cl_util_pdf_source=>method_get( text      = '<form>a `b`</form>'
                                               interface = `ZIF_ANY` ) ).
    " no text: a method that returns none
    cl_abap_unit_assert=>assert_equals(
        exp = |  METHOD zif_any~get.\n\n    result = ``.\n\n  ENDMETHOD.\n|
        act = zabaputil_cl_util_pdf_source=>method_get( text      = ``
                                               interface = `zif_any` ) ).
  ENDMETHOD.

  METHOD method_in_statements.
    " 100 characters a literal, 100 literals a statement - and the text
    " comes back out of it
    DATA lv_text TYPE string.
    DATA lv_method TYPE string.
    DATA lv_line_feed TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA lv_line LIKE LINE OF lt_line.
      DATA temp2 TYPE xsdboolean.
    lv_text = repeat( val = '0123456789`'
                            occ = 2000 ).
    lv_method = zabaputil_cl_util_pdf_source=>method_get( text      = lv_text
                                                       interface = `zif_any` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = lv_method
                                                     sub = `result = result &&` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lv_method
                                                     sub = |`.\n| ) ).
    lv_line_feed = |\n|.
    SPLIT lv_method AT lv_line_feed INTO TABLE lt_line.
    LOOP AT lt_line INTO lv_line.
      temp2 = boolc( strlen( lv_line ) <= 220 ).
      cl_abap_unit_assert=>assert_true( temp2 ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabaputil_cl_util_pdf_source=>form_text( lv_method ) ).
  ENDMETHOD.

  METHOD class_with_another_form.
    " the method the class has returns the new text; its first line - the
    " interface as this class names it - and everything else stay
    DATA lv_class TYPE string.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA lv_again TYPE string.
    lv_class = zabaputil_cl_util_pdf_source=>with_form( val       = mv_class
                                                     text      = `<form><FORMAT>A3</FORMAT></form>`
                                                     interface = `zabaputil_if_util_pdf_data` ).
    cl_abap_unit_assert=>assert_equals( exp = `<form><FORMAT>A3</FORMAT></form>`
                                        act = zabaputil_cl_util_pdf_source=>form_text( lv_class ) ).
    temp3 = boolc( lv_class CS |  METHOD zmy_if_pdf_data~get.\n\n    result = `<form><FORMAT>A3</FORMAT></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.| ).
    cl_abap_unit_assert=>assert_true(
        temp3 ).
    temp4 = boolc( lv_class CS `A5` ).
    cl_abap_unit_assert=>assert_false( temp4 ).
    temp5 = boolc( lv_class CS |  METHOD read.\n    me->vbeln = vbeln.\n  ENDMETHOD.| ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_source=>fields( mv_class )
                                        act = zabaputil_cl_util_pdf_source=>fields( lv_class ) ).
    " and once more: what was written is read and replaced the same way
    lv_again = zabaputil_cl_util_pdf_source=>with_form( val       = lv_class
                                                     text      = `<form></form>`
                                                     interface = `zabaputil_if_util_pdf_data` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_again sub = `~get.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<form></form>` act = zabaputil_cl_util_pdf_source=>form_text( lv_again ) ).
  ENDMETHOD.

  METHOD class_without_the_method.
    " an implementation without get( ): the method is added, for the
    " interface the class names
    DATA lv_class TYPE string.
    DATA lv_result TYPE string.
    lv_class =
      |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zmy_if_pdf_data.\n    DATA a TYPE string.\n| &&
      |ENDCLASS.\n\nCLASS zcl_new IMPLEMENTATION.\n\nENDCLASS.\n|.
    lv_result = zabaputil_cl_util_pdf_source=>with_form( val       = lv_class
                                                      text      = `<form></form>`
                                                      interface = `zabaputil_if_util_pdf_data` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zmy_if_pdf_data.\n    DATA a TYPE string.\n| &&
              |ENDCLASS.\n\nCLASS zcl_new IMPLEMENTATION.\n\n| &&
              |  METHOD zmy_if_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_result ).
  ENDMETHOD.

  METHOD class_without_a_body.
    " a definition alone: an implementation with the method, for the
    " interface of the editor when the class names none
    DATA lv_class TYPE string.
    DATA lv_result TYPE string.
    lv_class = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA a TYPE string.\nENDCLASS.|.
    lv_result = zabaputil_cl_util_pdf_source=>with_form( val       = lv_class
                                                      text      = `<form></form>`
                                                      interface = `zabaputil_if_util_pdf_data` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_new DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA a TYPE string.\nENDCLASS.\n\n| &&
              |CLASS zcl_new IMPLEMENTATION.\n\n| &&
              |  METHOD zabaputil_if_util_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_result ).
  ENDMETHOD.

  METHOD class_of_a_form.
    " a form without a class: the fields it names are the attributes. A
    " field of a structure makes the structure, a table element the table,
    " an image that comes from the data its bytes; a name that is no name
    " and the numbers of the pages make nothing
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp7 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp1 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp2 LIKE LINE OF temp1.
    ls_form = zabaputil_cl_util_pdf_form=>new_form( ).
    ls_form-header = `Note {VBELN}, page {page} of {pages}`.
    CLEAR temp7.
    CLEAR temp8.
    temp8-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    temp8-text = `{NAME} in {address-city}, {ADDRESS-GEO-LAT} {VBELN} {1BAD} {a b} {open`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp8-source = `t_items`.
    CLEAR temp1.
    temp2-name = `posnr`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `ARKTX`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = ``.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `posnr`.
    INSERT temp2 INTO TABLE temp1.
    temp8-t_column = temp1.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    temp8-source = `LOGO`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp8-source = `NAME`.
    INSERT temp8 INTO TABLE temp7.
    ls_form-t_element = temp7.
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_my_form DEFINITION\n  PUBLIC\n  FINAL\n  CREATE PUBLIC.\n\n| &&
              |  PUBLIC SECTION.\n\n| &&
              |    INTERFACES zabaputil_if_util_pdf_data.\n\n| &&
              |    TYPES:\n      BEGIN OF ty_s_address_geo,\n        lat TYPE string,\n      END OF ty_s_address_geo.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_address,\n        city TYPE string,\n        geo TYPE ty_s_address_geo,\n| &&
              |      END OF ty_s_address.\n| &&
              |    TYPES:\n      BEGIN OF ty_s_t_items,\n        posnr TYPE string,\n        arktx TYPE string,\n| &&
              |      END OF ty_s_t_items.\n| &&
              |    TYPES ty_t_t_items TYPE STANDARD TABLE OF ty_s_t_items WITH DEFAULT KEY.\n\n| &&
              |    DATA vbeln TYPE string.\n| &&
              |    DATA name TYPE string.\n| &&
              |    DATA address TYPE ty_s_address.\n| &&
              |    DATA t_items TYPE ty_t_t_items.\n| &&
              |    DATA logo TYPE xstring.\n\n| &&
              |  PROTECTED SECTION.\n  PRIVATE SECTION.\nENDCLASS.\n\n\n| &&
              |CLASS zcl_my_form IMPLEMENTATION.\n\n| &&
              |  METHOD zabaputil_if_util_pdf_data~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = zabaputil_cl_util_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                  interface = `zabaputil_if_util_pdf_data`
                                                  form      = ls_form
                                                  text      = `<form></form>` ) ).
  ENDMETHOD.

  METHOD class_of_an_empty_form.
    " nothing named: a class without attributes, still a form
    DATA lv_class TYPE string.
    lv_class = zabaputil_cl_util_pdf_source=>class_of_form( name      = `zcl_empty`
                                                         interface = `zif_any`
                                                         form      = zabaputil_cl_util_pdf_form=>new_form( )
                                                         text      = `<form></form>` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |CLASS zcl_empty DEFINITION\n  PUBLIC\n  FINAL\n  CREATE PUBLIC.\n\n  PUBLIC SECTION.\n\n| &&
              |    INTERFACES zif_any.\n\n  PROTECTED SECTION.\n  PRIVATE SECTION.\nENDCLASS.\n\n\n| &&
              |CLASS zcl_empty IMPLEMENTATION.\n\n  METHOD zif_any~get.\n\n    result = `<form></form>`.\n\n  ENDMETHOD.\n\nENDCLASS.\n|
        act = lv_class ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>fields( lv_class ) ).
  ENDMETHOD.

  METHOD definition_and_the_rest.
    " the definition part - what is maintained as the model - and what
    " follows it; together they are the class again
    DATA lv_definition TYPE string.
    DATA lv_implementation TYPE string.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    lv_definition = zabaputil_cl_util_pdf_source=>definition( mv_class ).
    lv_implementation = zabaputil_cl_util_pdf_source=>implementation( mv_class ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_definition
                                                    sub = `CLASS zcl_my_note DEFINITION PUBLIC FINAL CREATE PUBLIC.` ) ).
    temp6 = boolc( lv_definition CS |    DATA secret TYPE string.\n\nENDCLASS.| ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = `ENDCLASS.`
                                        act = substring( val = lv_definition
                                                         off = strlen( lv_definition ) - 9 ) ).
    temp7 = boolc( lv_definition CS `IMPLEMENTATION` ).
    cl_abap_unit_assert=>assert_false( temp7 ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = find( val = lv_implementation
                                                    sub = `CLASS zcl_my_note IMPLEMENTATION.` ) ).
    cl_abap_unit_assert=>assert_equals( exp = mv_class
                                        act = |{ lv_definition }\n\n{ lv_implementation }| ).
    " the fields and the form are where they belong
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_source=>fields( mv_class )
                                        act = zabaputil_cl_util_pdf_source=>fields( lv_definition ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_source=>form_text( mv_class )
                                        act = zabaputil_cl_util_pdf_source=>form_text( lv_implementation ) ).

    " a definition alone, one that is not finished, a text that is none
    cl_abap_unit_assert=>assert_equals( exp = lv_definition
                                        act = zabaputil_cl_util_pdf_source=>definition( lv_definition ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>implementation( lv_definition ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |class zcl_a definition.\n  public section.\n    data a type |
        act = zabaputil_cl_util_pdf_source=>definition( |" first\nclass zcl_a definition.\n  public section.\n    data a type | ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>definition( `<form></form>` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>implementation( `<form></form>` ) ).
  ENDMETHOD.

  METHOD interface_of_a_form.
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_source=>has_interface( mv_class ) ).
    " under every name a copy gives it: the catalog's, a consumer's (z2ui5_if_utk_pdf_data)
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES zabaputil_if_util_pdf_data.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_true(
        zabaputil_cl_util_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES z2ui5_if_utk_pdf_data.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    INTERFACES zif_other.\nENDCLASS.| ) ).
    " in a comment it is not named
    cl_abap_unit_assert=>assert_false(
        zabaputil_cl_util_pdf_source=>has_interface( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    " INTERFACES zabaputil_if_util_pdf_data.\nENDCLASS.| ) ).
  ENDMETHOD.

  METHOD sample_data_of_a_source.
    " a class nobody can create still prints with values: a structure of
    " its public attributes, filled like an instance would be
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    DATA lt_data TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA lt_source TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA ls_form TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA temp9 TYPE zabaputil_cl_util_pdf_form=>ty_t_element.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp3 TYPE zabaputil_cl_util_pdf_form=>ty_t_column.
    DATA temp4 LIKE LINE OF temp3.
    DATA lo_pdf TYPE REF TO zabaputil_cl_util_pdf.
    DATA lv_content TYPE string.
    DATA temp8 TYPE xsdboolean.
    lr_data = zabaputil_cl_util_pdf_source=>sample_data( mv_class ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    cl_abap_unit_assert=>assert_equals(
        exp = `VBELN / NAME / CITY / {SECRET}`
        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{VBELN} / {NAME} / {ADDRESS-CITY} / {SECRET}`
                                          data = <data> ) ).
    " the same fields the source lists
    lt_data = zabaputil_cl_util_pdf_form=>fields( <data> ).
    lt_source = zabaputil_cl_util_pdf_source=>fields( mv_class ).
    SORT lt_data BY parent path.
    SORT lt_source BY parent path.
    cl_abap_unit_assert=>assert_equals( exp = lt_source act = lt_data ).

    " and a form prints its table with three rows of it
    ls_form = zabaputil_cl_util_pdf_form=>new_form( ).
    CLEAR temp9.
    temp10-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    temp10-source = `T_ITEMS`.
    CLEAR temp3.
    temp4-name = `POSNR`.
    temp4-title = `Item`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `LFIMG`.
    temp4-title = `Quantity`.
    INSERT temp4 INTO TABLE temp3.
    temp10-t_column = temp3.
    INSERT temp10 INTO TABLE temp9.
    ls_form-t_element = temp9.
    lo_pdf = zabaputil_cl_util_pdf_form=>build( val  = ls_form
                                             data = <data> ).
    lv_content = lo_pdf->page( 1 )->content( ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = count( val = lv_content
                                                     sub = ` Tj` ) ).
    temp8 = boolc( lv_content CS |{ lo_pdf->font( `Helvetica` )->encode( `37.50` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
  ENDMETHOD.

  METHOD sample_data_step_by_step.
    " sample_data( ) leaves a preview without data when one of its steps
    " fails, and says nothing about it. Here the steps run one by one and an
    " attribute at a time, so a system that refuses one names the step, the
    " attribute and what it said
    DATA lt_node TYPE zabaputil_cl_util_pdf_context=>ty_t_type_node.
    DATA lr_data TYPE REF TO data.
    DATA lv_what TYPE string.
    DATA lx_step TYPE REF TO cx_root.

    FIELD-SYMBOLS <data> TYPE any.

    DATA ls_declared TYPE zabaputil_cl_util_pdf_source=>ty_s_declared.
    DATA ls_attribute LIKE LINE OF ls_declared-t_attribute.
      DATA temp11 TYPE zabaputil_cl_util_pdf_context=>ty_s_type_node.
      DATA temp9 TYPE xsdboolean.
    ls_declared = zabaputil_cl_util_pdf_source=>declared( mv_class ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( ls_declared-t_attribute )
                                        msg = `the public attributes of the source` ).

    LOOP AT ls_declared-t_attribute INTO ls_attribute.
      lv_what = |{ ls_attribute-name } TYPE { ls_attribute-type }|.
      cl_abap_unit_assert=>assert_true( act = zabaputil_cl_util_pdf_source=>is_name( ls_attribute-name )
                                        msg = |no name of a component: { lv_what }| ).

      " the declaration as nodes
      CLEAR lt_node.
      CLEAR temp11.
      temp11-id = 1.
      temp11-kind = `S`.
      INSERT temp11 INTO TABLE lt_node.
      TRY.
          zabaputil_cl_util_pdf_source=>nodes_of( EXPORTING declared = ls_declared
                                                            type     = ls_attribute-type
                                                            depth    = 0
                                                            parent   = 1
                                                            name     = ls_attribute-name
                                                  CHANGING  nodes    = lt_node ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |nodes of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      temp9 = boolc( lines( lt_node ) > 1 ).
      cl_abap_unit_assert=>assert_true( act = temp9
                                        msg = |no node of { lv_what }| ).

      " the nodes as a type, and data of it
      CLEAR lr_data.
      TRY.
          lr_data = zabaputil_cl_util_pdf_context=>rtti_create_data_by_nodes( lt_node ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |type of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      cl_abap_unit_assert=>assert_bound( act = lr_data
                                         msg = |no data of { lv_what }| ).

      " the data with its sample values
      ASSIGN lr_data->* TO <data>.
      TRY.
          zabaputil_cl_util_pdf_form=>sample( CHANGING data = <data> ).
        CATCH cx_root INTO lx_step.
          cl_abap_unit_assert=>fail( |values of { lv_what }: { lx_step->get_text( ) }| ).
      ENDTRY.
      cl_abap_unit_assert=>assert_not_initial( act = <data>
                                               msg = |no value of { lv_what }| ).
      cl_abap_unit_assert=>assert_not_initial( act = zabaputil_cl_util_pdf_form=>fields( <data> )
                                               msg = |no field of { lv_what }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD sample_data_that_is_none.
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    " nothing declared, no class, a source somebody is in the middle of
    cl_abap_unit_assert=>assert_not_bound(
        zabaputil_cl_util_pdf_source=>sample_data( |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\nENDCLASS.| ) ).
    cl_abap_unit_assert=>assert_not_bound( zabaputil_cl_util_pdf_source=>sample_data( `` ) ).
    lr_data = zabaputil_cl_util_pdf_source=>sample_data(
        |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\n    DATA ok TYPE string.\n    DATA ok TYPE i.\n    DATA 1bad TYPE i.\n| &&
        |    DATA o_ref TYPE REF TO object.\n    TYPES: BEGIN OF ty_s_empty, END OF ty_s_empty.\n| &&
        |    DATA empty TYPE ty_s_empty.\n    DATA t_of TYPE STANDARD TABLE OF ty_s_empty.\n    DATA half TYPE | ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    cl_abap_unit_assert=>assert_equals( exp = `OK`
                                        act = zabaputil_cl_util_pdf_form=>resolve( val  = `{OK}`
                                                                          data = <data> ) ).
  ENDMETHOD.

  METHOD call_of_a_class.
    " how a program prints the form: a value per attribute, by its type
    cl_abap_unit_assert=>assert_equals(
        exp = |" Print the form zcl_my_note: an instance, its attributes, one call.\n| &&
              |DATA(lo_form) = NEW zcl_my_note( ).\n\n| &&
              |" the data of this print\n| &&
              |lo_form->vbeln = `...`.\n| &&
              |lo_form->name = `...`.\n| &&
              |lo_form->address-street = `...`.\n| &&
              |lo_form->address-city = `...`.\n| &&
              |INSERT VALUE #( posnr = 1\n                arktx = `...`\n                lfimg = 1 ) INTO TABLE lo_form->t_items.\n\n| &&
              |" the file, as an xstring - to download, to mail, to store\n| &&
              |DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>print( lo_form ).\n|
        act = zabaputil_cl_util_pdf_source=>call_example( val        = mv_class
                                                 form_class = `ZABAPUTIL_CL_UTIL_PDF_FORM` ) ).
    " no attributes: nothing to fill; no class: no call
    cl_abap_unit_assert=>assert_equals(
        exp = |" Print the form zcl_a: an instance, its attributes, one call.\nDATA(lo_form) = NEW zcl_a( ).\n\n| &&
              |" the file, as an xstring - to download, to mail, to store\nDATA(lv_pdf) = zcl_print=>print( lo_form ).\n|
        act = zabaputil_cl_util_pdf_source=>call_example( val        = |CLASS zcl_a DEFINITION.\n  PUBLIC SECTION.\nENDCLASS.|
                                                 form_class = `zcl_print` ) ).
    cl_abap_unit_assert=>assert_initial( zabaputil_cl_util_pdf_source=>call_example( val        = `<form></form>`
                                                                            form_class = `zcl_print` ) ).
  ENDMETHOD.

  METHOD numeric_text_length.
    " TYPE n LENGTH 18 is 18 digits in the preview: an SSCC a scanner reads
    DATA lr_data TYPE REF TO data.
    FIELD-SYMBOLS <data> TYPE data.
    FIELD-SYMBOLS <sscc> TYPE any.
    FIELD-SYMBOLS <plain> TYPE any.
    DATA temp10 TYPE xsdboolean.
    lr_data = zabaputil_cl_util_pdf_source=>sample_data(
        |CLASS zcl_label DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
        |    DATA sscc TYPE n LENGTH 18.\n    DATA plain TYPE n.\nENDCLASS.\n| ).
    cl_abap_unit_assert=>assert_bound( act = lr_data
                                       msg = `no sample data of the label` ).
    ASSIGN lr_data->* TO <data>.
    ASSIGN COMPONENT `SSCC` OF STRUCTURE <data> TO <sscc>.
    cl_abap_unit_assert=>assert_equals( exp = `000000000000000001` act = |{ <sscc> }| ).
    ASSIGN COMPONENT `PLAIN` OF STRUCTURE <data> TO <plain>.
    cl_abap_unit_assert=>assert_equals( exp = 10 act = strlen( |{ <plain> }| ) ).
    " and the call of the class gives it a number
    temp10 = boolc( zabaputil_cl_util_pdf_source=>call_example( val = |CLASS zcl_label DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    DATA sscc TYPE n LENGTH 18.\nENDCLASS.\n| form_class = `zcl_form` ) CS |lo_form->sscc = 1.\n| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD call_for_702.
    " CREATE OBJECT, declarations up front, a work area per table
    DATA lv_call TYPE string.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    DATA temp18 TYPE xsdboolean.
    lv_call = zabaputil_cl_util_pdf_source=>call_example( val        = mv_class
                                                       form_class = `zcl_pdf_form`
                                                       classic    = abap_true ).
    temp11 = boolc( lv_call CS |DATA lo_form TYPE REF TO zcl_my_note.\n| ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    temp12 = boolc( lv_call CS |DATA ls_t_items LIKE LINE OF lo_form->t_items.\n| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    temp13 = boolc( lv_call CS |CREATE OBJECT lo_form.\n| ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    temp14 = boolc( lv_call CS |CLEAR ls_t_items.\nls_t_items-posnr = 1.\nls_t_items-arktx = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    temp15 = boolc( lv_call CS |APPEND ls_t_items TO lo_form->t_items.\n| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( lv_call CS |lv_pdf = zcl_pdf_form=>print( lo_form ).\n| ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    " the declarations come before the first statement
    temp17 = boolc( find( val = lv_call sub = `DATA ls_t_items` ) < find( val = lv_call sub = `CREATE OBJECT` ) ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    temp18 = boolc( lv_call CS `VALUE #` OR lv_call CS `NEW ` OR lv_call CS `DATA(` ).
    cl_abap_unit_assert=>assert_false( temp18 ).
  ENDMETHOD.

  METHOD check_a_good_class.
    " a class with the interface of a form: only what the reader does not
    " know - vbak-vbeln is no type it could look up
    DATA temp12 TYPE zabaputil_cl_util_pdf_source=>ty_t_message.
    DATA ls_message LIKE LINE OF temp12.
    temp12 = zabaputil_cl_util_pdf_source=>check( mv_class ).
    LOOP AT temp12 INTO ls_message.
      cl_abap_unit_assert=>assert_equals( exp = `Information`
                                          act = ls_message-type
                                          msg = ls_message-text ).
    ENDLOOP.
  ENDMETHOD.

  METHOD type_of_the_dictionary.
    FIELD-SYMBOLS <data> TYPE any.
    FIELD-SYMBOLS <id>   TYPE any.

    " a structure of the dictionary - the table of the messages - has its
    " fields there
    DATA lv_class TYPE string.
    DATA lt_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA temp19 TYPE xsdboolean.
    DATA temp1 LIKE sy-subrc.
    DATA temp20 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    DATA lr_data TYPE REF TO data.
    DATA temp21 TYPE xsdboolean.
    DATA temp13 TYPE zabaputil_cl_util_pdf_source=>ty_t_message.
    DATA ls_message LIKE LINE OF temp13.
    lv_class = |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
                     |    INTERFACES zif_pdf_data.\n    DATA row TYPE t100.\nENDCLASS.\n|.
    lt_field = zabaputil_cl_util_pdf_source=>fields( lv_class ).
    READ TABLE lt_field WITH KEY path = `ROW-ARBGB` kind = `VALUE` TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp19 = boolc( temp1 = 0 ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    READ TABLE lt_field WITH KEY path = `ROW` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp20 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_false( temp20 ).

    " the data of the preview has its type
    lr_data = zabaputil_cl_util_pdf_source=>sample_data( lv_class ).
    cl_abap_unit_assert=>assert_bound( lr_data ).
    ASSIGN lr_data->* TO <data>.
    ASSIGN COMPONENT `ROW-ARBGB` OF STRUCTURE <data> TO <id>.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_not_initial( <id> ).

    " a value for every field, and nothing to report
    temp21 = boolc( zabaputil_cl_util_pdf_source=>call_example( val = lv_class form_class = `zcl_form` ) CS |lo_form->row-arbgb = `...`.\n| ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    temp13 = zabaputil_cl_util_pdf_source=>check( lv_class ).
    LOOP AT temp13 INTO ls_message.
      cl_abap_unit_assert=>assert_char_np( act = ls_message-text
                                           exp = `*T100*` ).
    ENDLOOP.
  ENDMETHOD.

  METHOD check_finds_problems.
    DATA lt_none TYPE zabaputil_cl_util_pdf_source=>ty_t_message.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_none.
    DATA temp15 LIKE sy-tabix.
    DATA lt_message TYPE zabaputil_cl_util_pdf_source=>ty_t_message.
    DATA lv_all TYPE string.
    DATA ls_message LIKE LINE OF lt_message.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_message.
    DATA temp17 LIKE sy-tabix.
    lt_none = zabaputil_cl_util_pdf_source=>check( `DATA x TYPE i.` ).
    temp15 = sy-tabix.
    READ TABLE lt_none INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Error` act = <temp14>-type ).

    lt_message = zabaputil_cl_util_pdf_source=>check(
        |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n| &&
        |    TYPES: BEGIN OF ty_s, a TYPE i.\n| &&
        |    DATA a TYPE ty_s.\n    DATA a TYPE string.\n    DATA b TYPE zno_such_type.\n| ).
    lv_all = ``.
    LOOP AT lt_message INTO ls_message.
      lv_all = |{ lv_all }{ ls_message-type }: { ls_message-text }\n|.
    ENDLOOP.
    temp22 = boolc( lv_all CS `Error: ENDCLASS. is missing` ).
    cl_abap_unit_assert=>assert_true( act = temp22
                                      msg = lv_all ).
    temp23 = boolc( lv_all CS `Warning: The public section names no interface` ).
    cl_abap_unit_assert=>assert_true( act = temp23
                                      msg = lv_all ).
    temp24 = boolc( lv_all CS `Error: A BEGIN OF has no END OF` ).
    cl_abap_unit_assert=>assert_true( act = temp24
                                      msg = lv_all ).
    temp25 = boolc( lv_all CS `Information: ZNO_SUCH_TYPE is no type of the class` ).
    cl_abap_unit_assert=>assert_true( act = temp25
                                      msg = lv_all ).

    " a structure that is closed: what is declared twice is found
    lt_message = zabaputil_cl_util_pdf_source=>check(
        |CLASS zcl_x DEFINITION PUBLIC.\n  PUBLIC SECTION.\n    INTERFACES zif_pdf_data.\n| &&
        |    DATA a TYPE i.\n    DATA a TYPE string.\nENDCLASS.\n| ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt_message ) ).
    temp17 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `A is declared twice.` act = <temp16>-text ).
  ENDMETHOD.

ENDCLASS.
