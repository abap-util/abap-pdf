CLASS ltcl_struct DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS off_does_nothing        FOR TESTING.
    METHODS document_is_the_root    FOR TESTING.
    METHODS open_and_close          FOR TESTING.
    METHODS type_not_standard       FOR TESTING.
    METHODS tree_written            FOR TESTING.
    METHODS parent_tree             FOR TESTING.
    METHODS attributes              FOR TESTING.

    "! The file in hex holds this ASCII text
    METHODS has
      IMPORTING
        file          TYPE xstring
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS ltcl_struct IMPLEMENTATION.

  METHOD has.

    DATA lv_hex TYPE string.
    DATA temp1 TYPE xsdboolean.

    lv_hex = file.
    temp1 = boolc( find( val = lv_hex sub = zabaputil_cl_util_pdf_writer=>hex( text ) ) >= 0 ).
    result = temp1.

  ENDMETHOD.

  METHOD off_does_nothing.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    DATA temp1 TYPE zabaputil_cl_util_pdf_struct=>ty_t_page.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    CREATE OBJECT lo_writer TYPE zabaputil_cl_util_pdf_writer EXPORTING COMPRESS = abap_false.
    cl_abap_unit_assert=>assert_false( lo_struct->is_active( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_struct->add( `P` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_struct->open( tag = `Sect` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_struct->current( ) ).
    lo_struct->close( ).
    " nothing is written, no number is taken
    CLEAR temp1.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lo_struct->write( writer = lo_writer
                                                                t_page = temp1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_writer->reserve( ) ).
  ENDMETHOD.

  METHOD document_is_the_root.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    lo_struct->activate( ).
    lo_struct->activate( ).
    cl_abap_unit_assert=>assert_true( lo_struct->is_active( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Document` act = lo_struct->tag( 1 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_struct->add( `P` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = lo_struct->tag( 2 ) ).
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 3 ) ).
  ENDMETHOD.

  METHOD open_and_close.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lv_table TYPE i.
    DATA lv_row TYPE i.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    lo_struct->activate( ).
    lv_table = lo_struct->open( tag = `Table` ).
    lv_row = lo_struct->add( `TR` ).
    cl_abap_unit_assert=>assert_equals( exp = lv_table act = lo_struct->current( ) ).
    " an element there is, opened once more
    lo_struct->open( id = lv_row ).
    cl_abap_unit_assert=>assert_equals( exp = lv_row act = lo_struct->current( ) ).
    lo_struct->close( ).
    lo_struct->close( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
    " once too often: the Document stays
    lo_struct->close( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
  ENDMETHOD.

  METHOD type_not_standard.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA temp2 TYPE string_table.
    DATA lt_tag LIKE temp2.
    DATA lv_tag LIKE LINE OF lt_tag.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    lo_struct->activate( ).
    CLEAR temp2.
    INSERT `Paragraph` INTO TABLE temp2.
    INSERT `h1` INTO TABLE temp2.
    INSERT `` INTO TABLE temp2.
    INSERT `P H1` INTO TABLE temp2.
    lt_tag = temp2.
    LOOP AT lt_tag INTO lv_tag.
      TRY.
          lo_struct->add( lv_tag ).
          cl_abap_unit_assert=>fail( lv_tag ).
        CATCH zabaputil_cx_util_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD tree_written.
    " a heading and a paragraph that goes over two pages; the pages are
    " the objects 1 and 2
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    DATA lo_first TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lo_second TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_first TYPE i.
    DATA lv_second TYPE i.
    DATA lv_text TYPE i.
    DATA temp4 TYPE zabaputil_cl_util_pdf_struct=>ty_t_page.
    DATA temp5 LIKE LINE OF temp4.
    DATA lv_root TYPE i.
    DATA lv_file TYPE xstring.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    CREATE OBJECT lo_writer TYPE zabaputil_cl_util_pdf_writer EXPORTING COMPRESS = abap_false.
    CREATE OBJECT lo_first TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    CREATE OBJECT lo_second TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    lo_struct->activate( ).
    lv_first = lo_writer->add_object( `<< /Type /Page >>` ).
    lv_second = lo_writer->add_object( `<< /Type /Page >>` ).
    lo_struct->content( id   = lo_struct->add( `H1` )
                        page = lo_first
                        mcid = 0 ).
    lv_text = lo_struct->add( `P` ).
    lo_struct->content( id   = lv_text
                        page = lo_first
                        mcid = 1 ).
    lo_struct->content( id   = lv_text
                        page = lo_second
                        mcid = 0 ).
    CLEAR temp4.
    temp5-page = lo_first.
    temp5-id = lv_first.
    INSERT temp5 INTO TABLE temp4.
    temp5-page = lo_second.
    temp5-id = lv_second.
    INSERT temp5 INTO TABLE temp4.
    lv_root = lo_struct->write( writer = lo_writer
                                      t_page = temp4 ).
    lv_file = lo_writer->render( lv_root ).
    " the root 3, the Document 4, the heading 5, the paragraph 6, the parent tree 7
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lv_root ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |3 0 obj\n<< /Type /StructTreeRoot /K [ 4 0 R ] /ParentTree 7 0 R /ParentTreeNextKey 2 >>| ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |4 0 obj\n<< /Type /StructElem /S /Document /P 3 0 R /K [ 5 0 R 6 0 R ] >>| ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |5 0 obj\n<< /Type /StructElem /S /H1 /P 4 0 R /K [ << /Type /MCR /Pg 1 0 R /MCID 0 >> ] >>| ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |6 0 obj\n<< /Type /StructElem /S /P /P 4 0 R /K [ << /Type /MCR /Pg 1 0 R /MCID 1 >> | &&
               |<< /Type /MCR /Pg 2 0 R /MCID 0 >> ] >>| ) ).
  ENDMETHOD.

  METHOD parent_tree.
    " a page says by the identifier of its marked content which element
    " that is; an annotation by its key. A page without content is there
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    DATA lo_first TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lo_second TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lo_other TYPE REF TO zabaputil_cl_util_pdf_page.
    DATA lv_text TYPE i.
    DATA lv_link TYPE i.
    DATA temp6 TYPE zabaputil_cl_util_pdf_struct=>ty_t_page.
    DATA temp7 LIKE LINE OF temp6.
    DATA lv_root TYPE i.
    DATA lv_file TYPE xstring.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    CREATE OBJECT lo_writer TYPE zabaputil_cl_util_pdf_writer EXPORTING COMPRESS = abap_false.
    CREATE OBJECT lo_first TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    CREATE OBJECT lo_second TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    CREATE OBJECT lo_other TYPE zabaputil_cl_util_pdf_page EXPORTING width = 100 height = 100 scale = 1.
    lo_struct->activate( ).
    lv_text = lo_struct->add( `P` ).
    lv_link = lo_struct->add( `Link` ).
    lo_struct->content( id   = lv_text
                        page = lo_second
                        mcid = 0 ).
    lo_struct->annotation( id     = lv_link
                           page   = lo_second
                           object = 9
                           key    = 2 ).
    " of a page that is not in the document: left out
    lo_struct->content( id   = lv_text
                        page = lo_other
                        mcid = 0 ).
    CLEAR temp6.
    temp7-page = lo_first.
    temp7-id = 20.
    INSERT temp7 INTO TABLE temp6.
    temp7-page = lo_second.
    temp7-id = 21.
    INSERT temp7 INTO TABLE temp6.
    lv_root = lo_struct->write( writer = lo_writer
                                      t_page = temp6 ).
    lv_file = lo_writer->render( lv_root ).
    " the root 1, the Document 2, the paragraph 3, the link 4, the tree 5
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |5 0 obj\n<< /Nums [ 0 [ ] 1 [ 3 0 R ] 2 4 0 R ] >>| ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/ParentTreeNextKey 3 >>` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/S /Link /P 2 0 R /K [ << /Type /OBJR /Obj 9 0 R /Pg 21 0 R >> ] >>| ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/S /P /P 2 0 R /K [ << /Type /MCR /Pg 21 0 R /MCID 0 >> ] >>| ) ).
  ENDMETHOD.

  METHOD attributes.
    DATA lo_struct TYPE REF TO zabaputil_cl_util_pdf_struct.
    DATA lo_writer TYPE REF TO zabaputil_cl_util_pdf_writer.
    DATA lv_row TYPE i.
    DATA temp8 TYPE zabaputil_cl_util_pdf_struct=>ty_t_page.
    DATA lv_file TYPE xstring.
    CREATE OBJECT lo_struct TYPE zabaputil_cl_util_pdf_struct.
    CREATE OBJECT lo_writer TYPE zabaputil_cl_util_pdf_writer EXPORTING COMPRESS = abap_false.
    lo_struct->activate( ).
    lv_row = lo_struct->add( `TR` ).
    lo_struct->add( tag    = `TH`
                    parent = lv_row
                    scope  = `Column` ).
    lo_struct->add( tag  = `Figure`
                    alt  = `Logo`
                    lang = `de-DE` ).
    CLEAR temp8.
    lv_file = lo_writer->render( lo_struct->write( writer = lo_writer
                                                         t_page = temp8 ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/S /TH /P 3 0 R /K [ ] /A << /O /Table /Scope /Column >> >>` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/S /Figure /P 2 0 R /K [ ] /Alt <{ zabaputil_cl_util_pdf_writer=>hex_utf16( `Logo` ) }> | &&
               |/Lang <{ zabaputil_cl_util_pdf_writer=>hex( `de-DE` ) }> >>| ) ).
  ENDMETHOD.

ENDCLASS.
