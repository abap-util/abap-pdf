CLASS zabaputil_cl_util_pdf_reader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A page of an existing PDF file, to be drawn on the pages of a new one
    " - a letterhead, a form printed elsewhere. zabaputil_cl_util_pdf=>import_page
    " creates it, zabaputil_cl_util_pdf_page=>place and =>background draw it.
    "
    " The page goes into the new file as a form XObject: its content,
    " decoded and joined, and its resources with every object they refer
    " to, copied byte for byte with new object numbers. The reader knows
    " cross-reference tables and streams, object streams and incremental
    " updates; FlateDecode is the one filter it decodes (the content of
    " the page, cross-reference and object streams) - the streams it only
    " copies may have any filter. Not supported: encrypted files.

    "! @parameter content  | the bytes of the PDF file
    "! @parameter page     | the page to import, from 1
    "! @parameter resource | the name in the resource dictionary, `P1`
    METHODS constructor
      IMPORTING
        content  TYPE xstring
        page     TYPE i DEFAULT 1
        resource TYPE clike DEFAULT `P1`.

    "! The name of the page in the resource dictionary of the pages
    METHODS resource
      RETURNING
        VALUE(result) TYPE string.

    "! The number of pages of the file
    METHODS page_count
      RETURNING
        VALUE(result) TYPE i.

    "! The width of the imported page, in points
    METHODS width
      RETURNING
        VALUE(result) TYPE f.

    "! The height of the imported page, in points
    METHODS height
      RETURNING
        VALUE(result) TYPE f.

    "! Write the page as a form XObject, and the objects it refers to
    "! @parameter result | the object number of the form XObject
    METHODS write
      IMPORTING
        writer        TYPE REF TO zabaputil_cl_util_pdf_writer
      RETURNING
        VALUE(result) TYPE i.

    "! A byte range of the file as text, one character per byte: the
    "! printable ASCII as it is, line feeds and returns as they are, every
    "! other byte a blank - for reading the structure, not the content
    METHODS text
      IMPORTING
        off           TYPE i
        len           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The same of any bytes
    CLASS-METHODS text_of
      IMPORTING
        data          TYPE xstring
        off           TYPE i
        len           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! Where the box of the page starts, in points: its left and lower edge
    METHODS origin_x
      RETURNING
        VALUE(result) TYPE f.

    METHODS origin_y
      RETURNING
        VALUE(result) TYPE f.

    TYPES:
      BEGIN OF ty_s_token,
        "! N number, M name, S string, H hex string, D << , E >>, A [ , B ], K keyword
        kind TYPE c LENGTH 1,
        off  TYPE i,
        len  TYPE i,
        text TYPE string,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH DEFAULT KEY.

    "! The tokens of a text of PDF syntax: numbers, names, strings,
    "! brackets, keywords - for the structure, not for content streams
    CLASS-METHODS tokens
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_token.

    "! The value of a key of a dictionary, as it is written: `12 0 R`,
    "! `[0 0 595 842]`, `<< ... >>`; empty when the dictionary has none
    "! @parameter dict | the dictionary, with or without its brackets
    "! @parameter key  | the key without the slash
    CLASS-METHODS dict_value
      IMPORTING
        dict          TYPE string
        key           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_entry,
        num    TYPE i,
        "! 1 at an offset, 2 in an object stream
        kind   TYPE i,
        offset TYPE i,
        stream TYPE i,
        index  TYPE i,
      END OF ty_s_entry.


    " an object as it is in the file
    TYPES:
      BEGIN OF ty_s_object,
        "! the value, a dictionary of a stream without the stream
        text      TYPE string,
        "! the same bytes in hex
        hex       TYPE string,
        is_stream TYPE abap_bool,
        "! the bytes of the stream, still encoded
        data      TYPE xstring,
      END OF ty_s_object.

    DATA mv_content  TYPE xstring.
    DATA mv_resource TYPE string.
    DATA mv_page     TYPE i.
    DATA mt_entry    TYPE HASHED TABLE OF ty_s_entry WITH UNIQUE KEY num.
    DATA mv_root     TYPE i.
    DATA mt_page     TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA mv_box      TYPE string.
    DATA mv_width    TYPE f.
    DATA mv_height   TYPE f.
    DATA mv_x0       TYPE f.
    DATA mv_y0       TYPE f.

    TYPES:
      BEGIN OF ty_s_map,
        old TYPE i,
        new TYPE i,
      END OF ty_s_map.
    " while the page is written: the objects copied so far, and the ones
    " still to copy
    DATA mt_map      TYPE HASHED TABLE OF ty_s_map WITH UNIQUE KEY old.
    DATA mt_queue    TYPE STANDARD TABLE OF ty_s_map WITH DEFAULT KEY.

    "! The object number of a reference `12 0 R`; 0 for anything else
    CLASS-METHODS ref
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS find_bytes
      IMPORTING
        val           TYPE string
        off           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS read_xref
      IMPORTING
        offset TYPE i.

    METHODS object
      IMPORTING
        num           TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_object.

    METHODS object_at
      IMPORTING
        offset        TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_object.

    "! The decoded bytes of a stream
    METHODS decode
      IMPORTING
        object        TYPE ty_s_object
      RETURNING
        VALUE(result) TYPE xstring.

    "! A value that may be a reference: the value of the object then
    METHODS resolve
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS collect_pages
      IMPORTING
        num   TYPE i
        depth TYPE i.

    "! A value of the page or of the pages above it
    METHODS inherited
      IMPORTING
        num           TYPE i
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The hex of a text with its references renumbered; new objects to
    "! copy are added to the queue
    METHODS renumber
      IMPORTING
        hex           TYPE string
        text          TYPE string
        writer        TYPE REF TO zabaputil_cl_util_pdf_writer
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabaputil_cl_util_pdf_reader IMPLEMENTATION.

  METHOD constructor.

    DATA lv_start TYPE i.
    DATA lv_tail TYPE i.
    DATA lv_end TYPE string.
    DATA lv_pos TYPE i.
    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_token.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_token.
    DATA temp6 LIKE sy-tabix.
    DATA lv_pages TYPE i.
    FIELD-SYMBOLS <temp7> LIKE LINE OF mt_page.
    DATA temp8 LIKE sy-tabix.
    DATA lt_number TYPE STANDARD TABLE OF f WITH DEFAULT KEY.
    DATA temp9 TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA ls_token LIKE LINE OF temp9.
      DATA temp10 LIKE LINE OF lt_number.
      DATA temp11 LIKE LINE OF lt_number.
      DATA temp12 LIKE LINE OF lt_number.
      DATA temp13 LIKE LINE OF lt_number.
      DATA temp14 LIKE LINE OF lt_number.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_number.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_number.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF lt_number.
    DATA temp20 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_number.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp21> LIKE LINE OF lt_number.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_number.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_number.
    DATA temp24 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_number.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_number.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_number.
    DATA temp15 LIKE sy-tabix.

    mv_content = content.
    mv_resource = resource.
    mv_page = page.

    IF xstrlen( mv_content ) < 16 OR text( off = 0 len = 5 ) <> `%PDF-`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: not a PDF file`.
    ENDIF.

    " startxref near the end: where the last cross-reference section is
    lv_tail = nmin( val1 = 1024
                          val2 = xstrlen( mv_content ) ).
    lv_end = text( off = xstrlen( mv_content ) - lv_tail
                         len = lv_tail ).
    lv_pos = find( val = lv_end
                         sub = `startxref`
                         occ = -1 ).
    IF lv_pos < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: the file has no startxref`.
    ENDIF.
    lt_token = tokens( substring( val = lv_end
                                        off = lv_pos + 9 ) ).
    IF NOT ( lt_token IS INITIAL ).
      temp4 = sy-tabix.
      READ TABLE lt_token INDEX 1 ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lt_token IS INITIAL OR <temp3>-kind <> `N`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: the file has no startxref`.
    ENDIF.
    temp6 = sy-tabix.
    READ TABLE lt_token INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_start = <temp5>-text.
    read_xref( lv_start ).

    IF mv_root = 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: the file has no catalog`.
    ENDIF.

    " the pages in their order
    lv_pages = ref( dict_value( dict = object( mv_root )-text
                                      key  = `Pages` ) ).
    collect_pages( num   = lv_pages
                   depth = 0 ).
    IF mv_page < 1 OR mv_page > lines( mt_page ).
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = |PDF: the file has no page { mv_page } - it has { lines( mt_page ) }|.
    ENDIF.

    " the size: the media box, of the page or the pages above it
    temp8 = sy-tabix.
    READ TABLE mt_page INDEX mv_page ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_box = resolve( inherited( num = <temp7>
                                 key = `MediaBox` ) ).
    temp9 = tokens( mv_box ).
    LOOP AT temp9 INTO ls_token WHERE kind = `N`.
      temp10 = ls_token-text.
      INSERT temp10 INTO TABLE lt_number.
    ENDLOOP.
    IF lines( lt_number ) <> 4.
      " US Letter, what a viewer assumes
      CLEAR lt_number.
      temp11 = 0.
      INSERT temp11 INTO TABLE lt_number.
      temp12 = 0.
      INSERT temp12 INTO TABLE lt_number.
      temp13 = 612.
      INSERT temp13 INTO TABLE lt_number.
      temp14 = 792.
      INSERT temp14 INTO TABLE lt_number.
      mv_box = `[0 0 612 792]`.
    ENDIF.
    temp16 = sy-tabix.
    READ TABLE lt_number INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_x0 = <temp15>.
    temp18 = sy-tabix.
    READ TABLE lt_number INDEX 2 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_y0 = <temp17>.
    temp20 = sy-tabix.
    READ TABLE lt_number INDEX 3 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE lt_number INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_width = <temp19> - <temp1>.
    temp22 = sy-tabix.
    READ TABLE lt_number INDEX 4 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp5 = sy-tabix.
    READ TABLE lt_number INDEX 2 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_height = <temp21> - <temp4>.
    " written anew: the numbers, whatever the file wrote around them
    temp24 = sy-tabix.
    READ TABLE lt_number INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp7 = sy-tabix.
    READ TABLE lt_number INDEX 2 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE lt_number INDEX 3 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp15 = sy-tabix.
    READ TABLE lt_number INDEX 4 ASSIGNING <temp11>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    mv_box = |[{ zabaputil_cl_util_pdf_writer=>num( <temp23> ) } { zabaputil_cl_util_pdf_writer=>num( <temp6> ) } | &&
             |{ zabaputil_cl_util_pdf_writer=>num( <temp2> ) } { zabaputil_cl_util_pdf_writer=>num( <temp11> ) }]|.

  ENDMETHOD.

  METHOD resource.

    result = mv_resource.

  ENDMETHOD.

  METHOD page_count.

    result = lines( mt_page ).

  ENDMETHOD.

  METHOD width.

    result = mv_width.

  ENDMETHOD.

  METHOD height.

    result = mv_height.

  ENDMETHOD.

  METHOD text.

    result = text_of( data = mv_content
                      off  = off
                      len  = len ).

  ENDMETHOD.

  METHOD origin_x.

    result = mv_x0.

  ENDMETHOD.

  METHOD origin_y.

    result = mv_y0.

  ENDMETHOD.

  METHOD text_of.

    DATA lv_x    TYPE x LENGTH 1.
    DATA lv_code TYPE i.
    DATA lt_char TYPE string_table.

    " the printable characters of ASCII, from the blank on
    CONSTANTS lc_ascii TYPE string VALUE ` !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_``abcdefghijklmnopqrstuvwxyz{|}~`.

    DATA lv_end TYPE i.
    DATA lv_off TYPE i.
        DATA temp1 TYPE string.
        DATA temp25 LIKE LINE OF lt_char.
        DATA temp26 LIKE LINE OF lt_char.
    lv_end = nmin( val1 = off + len
                         val2 = xstrlen( data ) ).
    lv_off = nmax( val1 = off
                         val2 = 0 ).
    WHILE lv_off < lv_end.
      lv_x = data+lv_off(1).
      lv_code = lv_x.
      IF lv_code >= 32 AND lv_code <= 126.
        temp1 = substring( val = lc_ascii off = lv_code - 32 len = 1 ).
        INSERT temp1 INTO TABLE lt_char.
      ELSEIF lv_code = 10.
        temp25 = |\n|.
        INSERT temp25 INTO TABLE lt_char.
      ELSEIF lv_code = 13.
        temp26 = |\r|.
        INSERT temp26 INTO TABLE lt_char.
      ELSE.
        INSERT ` ` INTO TABLE lt_char.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    result = concat_lines_of( lt_char ).

  ENDMETHOD.

  METHOD tokens.

    DATA ls_token TYPE ty_s_token.
    DATA lv_depth TYPE i.
    DATA lv_char  TYPE string.
    DATA lv_end   TYPE i.

    DATA lv_length TYPE i.
    DATA lv_off TYPE i.
        DATA temp27 TYPE i.
        DATA temp28 TYPE zabaputil_cl_util_pdf_reader=>ty_s_token-kind.
    lv_length = strlen( val ).
    lv_off = 0.
    WHILE lv_off < lv_length.
      lv_char = val+lv_off(1).
      CLEAR ls_token.
      ls_token-off = lv_off.

      " white space, a comment
      IF lv_char = ` ` OR lv_char = |\n| OR lv_char = |\r| OR lv_char = |\t|.
        lv_off = lv_off + 1.
        CONTINUE.
      ENDIF.
      IF lv_char = `%`.
        WHILE lv_off < lv_length AND val+lv_off(1) <> |\n| AND val+lv_off(1) <> |\r|.
          lv_off = lv_off + 1.
        ENDWHILE.
        CONTINUE.
      ENDIF.

      IF lv_char = `(`.
        " a literal string: balanced brackets, a backslash escapes
        ls_token-kind = `S`.
        lv_depth = 0.
        WHILE lv_off < lv_length.
          lv_char = val+lv_off(1).
          IF lv_char = `\`.
            lv_off = lv_off + 2.
            CONTINUE.
          ELSEIF lv_char = `(`.
            lv_depth = lv_depth + 1.
          ELSEIF lv_char = `)`.
            lv_depth = lv_depth - 1.
            IF lv_depth = 0.
              lv_off = lv_off + 1.
              EXIT.
            ENDIF.
          ENDIF.
          lv_off = lv_off + 1.
        ENDWHILE.
      ELSEIF lv_char = `<` AND lv_off + 1 < lv_length AND val+lv_off(2) = `<<`.
        ls_token-kind = `D`.
        lv_off = lv_off + 2.
      ELSEIF lv_char = `>` AND lv_off + 1 < lv_length AND val+lv_off(2) = `>>`.
        ls_token-kind = `E`.
        lv_off = lv_off + 2.
      ELSEIF lv_char = `<`.
        ls_token-kind = `H`.
        lv_end = find( val = val
                       sub = `>`
                       off = lv_off ).
        IF lv_end < 0.
          temp27 = lv_length.
        ELSE.
          temp27 = lv_end + 1.
        ENDIF.
        lv_off = temp27.
      ELSEIF lv_char = `[`.
        ls_token-kind = `A`.
        lv_off = lv_off + 1.
      ELSEIF lv_char = `]`.
        ls_token-kind = `B`.
        lv_off = lv_off + 1.
      ELSE.
        " a name, a number or a keyword: up to a delimiter
        IF lv_char = `/`.
          temp28 = `M`.
        ELSE.
          temp28 = `K`.
        ENDIF.
        ls_token-kind = temp28.
        lv_off = lv_off + 1.
        WHILE lv_off < lv_length.
          lv_char = val+lv_off(1).
          IF lv_char CA ` ()<>[]{}/%` OR lv_char = |\n| OR lv_char = |\r| OR lv_char = |\t|.
            EXIT.
          ENDIF.
          lv_off = lv_off + 1.
        ENDWHILE.
        IF ls_token-kind = `K` AND substring( val = val
                                              off = ls_token-off
                                              len = lv_off - ls_token-off ) CO `0123456789.+-`.
          ls_token-kind = `N`.
        ENDIF.
      ENDIF.

      ls_token-len = lv_off - ls_token-off.
      ls_token-text = substring( val = val
                                 off = ls_token-off
                                 len = ls_token-len ).
      INSERT ls_token INTO TABLE result.
    ENDWHILE.

  ENDMETHOD.

  METHOD dict_value.

    DATA lv_depth TYPE i.
    DATA lv_start TYPE i.
    DATA lv_index TYPE i.

    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA temp29 TYPE i.
    FIELD-SYMBOLS <temp8> LIKE LINE OF lt_token.
    DATA temp9 LIKE sy-tabix.
    DATA lv_level LIKE temp29.
    DATA ls_token LIKE LINE OF lt_token.
        DATA ls_first LIKE LINE OF lt_token.
        FIELD-SYMBOLS <temp10> LIKE LINE OF lt_token.
        DATA temp11 LIKE sy-tabix.
          DATA lv_inner TYPE i.
          DATA ls_inner LIKE LINE OF lt_token.
          FIELD-SYMBOLS <temp30> LIKE LINE OF lt_token.
          DATA temp31 LIKE sy-tabix.
          FIELD-SYMBOLS <temp12> LIKE LINE OF lt_token.
          DATA temp13 LIKE sy-tabix.
            FIELD-SYMBOLS <temp32> LIKE LINE OF lt_token.
            DATA temp33 LIKE sy-tabix.
    lt_token = tokens( dict ).
    " inside the outer brackets, at their level: a name, then its value
    IF lt_token IS NOT INITIAL.
      temp9 = sy-tabix.
      READ TABLE lt_token INDEX 1 ASSIGNING <temp8>.
      sy-tabix = temp9.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lt_token IS NOT INITIAL AND <temp8>-kind = `D`.
      temp29 = 1.
    ELSE.
      temp29 = 0.
    ENDIF.
    lv_level = temp29.
    LOOP AT lt_token INTO ls_token.
      lv_index = sy-tabix.
      IF lv_depth = lv_level AND ls_token-kind = `M` AND ls_token-text = |/{ key }|
          AND lv_index < lines( lt_token ).
        " the value: one token, a reference of three, or a bracketed one
        temp11 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 1 ASSIGNING <temp10>.
        sy-tabix = temp11.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_first = <temp10>.
        lv_start = ls_first-off.
        IF ls_first-kind = `D` OR ls_first-kind = `A`.
          lv_inner = 0.
          LOOP AT lt_token INTO ls_inner FROM lv_index + 1.
            IF ls_inner-kind = `D` OR ls_inner-kind = `A`.
              lv_inner = lv_inner + 1.
            ELSEIF ls_inner-kind = `E` OR ls_inner-kind = `B`.
              lv_inner = lv_inner - 1.
              IF lv_inner = 0.
                result = substring( val = dict
                                    off = lv_start
                                    len = ls_inner-off + ls_inner-len - lv_start ).
                RETURN.
              ENDIF.
            ENDIF.
          ENDLOOP.
          RETURN.
        ENDIF.
        IF ls_first-kind = `N` AND lv_index + 3 <= lines( lt_token ).
          temp31 = sy-tabix.
          READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp30>.
          sy-tabix = temp31.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp30>-kind = `N`.
            temp13 = sy-tabix.
            READ TABLE lt_token INDEX lv_index + 3 ASSIGNING <temp12>.
            sy-tabix = temp13.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
          ENDIF.
          IF <temp30>-kind = `N` AND <temp12>-text = `R`.
            temp33 = sy-tabix.
            READ TABLE lt_token INDEX lv_index + 3 ASSIGNING <temp32>.
            sy-tabix = temp33.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            result = substring( val = dict
                                off = lv_start
                                len = <temp32>-off + 1 - lv_start ).
            RETURN.
          ENDIF.
        ENDIF.
        result = ls_first-text.
        RETURN.
      ENDIF.
      IF ls_token-kind = `D` OR ls_token-kind = `A`.
        lv_depth = lv_depth + 1.
      ELSEIF ls_token-kind = `E` OR ls_token-kind = `B`.
        lv_depth = lv_depth - 1.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD ref.

    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    FIELD-SYMBOLS <temp34> LIKE LINE OF lt_token.
    DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_token.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_token.
    DATA temp5 LIKE sy-tabix.
      FIELD-SYMBOLS <temp36> LIKE LINE OF lt_token.
      DATA temp37 LIKE sy-tabix.
    lt_token = tokens( val ).
    IF lines( lt_token ) = 3.
      temp35 = sy-tabix.
      READ TABLE lt_token INDEX 1 ASSIGNING <temp34>.
      sy-tabix = temp35.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lines( lt_token ) = 3 AND <temp34>-kind = `N`.
      temp15 = sy-tabix.
      READ TABLE lt_token INDEX 2 ASSIGNING <temp14>.
      sy-tabix = temp15.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lines( lt_token ) = 3 AND <temp34>-kind = `N` AND <temp14>-kind = `N`.
      temp5 = sy-tabix.
      READ TABLE lt_token INDEX 3 ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lines( lt_token ) = 3 AND <temp34>-kind = `N` AND <temp14>-kind = `N` AND <temp4>-text = `R`.
      temp37 = sy-tabix.
      READ TABLE lt_token INDEX 1 ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = <temp36>-text.
    ENDIF.

  ENDMETHOD.

  METHOD find_bytes.

    " in the hex of the file, on a byte boundary
    DATA lv_hex TYPE string.
    DATA lv_file TYPE string.
    lv_hex = zabaputil_cl_util_pdf_writer=>hex( val ).
    lv_file = mv_content.
    result = off * 2.
    DO.
      result = find( val = lv_file
                     sub = lv_hex
                     off = result ).
      IF result < 0 OR result MOD 2 = 0.
        EXIT.
      ENDIF.
      result = result + 1.
    ENDDO.
    IF result >= 0.
      result = result DIV 2.
    ENDIF.

  ENDMETHOD.

  METHOD read_xref.

    DATA ls_entry TYPE ty_s_entry.
    DATA lv_trailer TYPE string.
    DATA lv_num   TYPE i.
    DATA lv_count TYPE i.
      DATA lv_end TYPE i.
      DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
      DATA lv_index TYPE i.
        FIELD-SYMBOLS <temp38> LIKE LINE OF lt_token.
        DATA temp39 LIKE sy-tabix.
        FIELD-SYMBOLS <temp40> LIKE LINE OF lt_token.
        DATA temp41 LIKE sy-tabix.
          DATA lv_kind TYPE zabaputil_cl_util_pdf_reader=>ty_s_token-text.
          FIELD-SYMBOLS <temp16> LIKE LINE OF lt_token.
          DATA temp17 LIKE sy-tabix.
          DATA lv_known TYPE abap_bool.
          DATA temp18 LIKE sy-subrc.
          DATA temp19 LIKE sy-subrc.
          DATA temp20 LIKE sy-tabix.
          DATA temp1 TYPE xsdboolean.
            FIELD-SYMBOLS <temp42> LIKE LINE OF lt_token.
            DATA temp43 LIKE sy-tabix.
            DATA temp44 TYPE zabaputil_cl_util_pdf_reader=>ty_s_entry.
      DATA lv_next TYPE i.
      DATA temp45 TYPE i.
      DATA lv_stream TYPE string.
        DATA temp46 TYPE i.
      DATA ls_object TYPE zabaputil_cl_util_pdf_reader=>ty_s_object.
      DATA lv_data TYPE xstring.
      DATA lt_width TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
      DATA temp47 TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
      DATA ls_w LIKE LINE OF temp47.
        DATA temp48 LIKE LINE OF lt_width.
      DATA lv_index_text TYPE string.
      DATA lt_section TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
      DATA temp49 TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
      DATA ls_i LIKE LINE OF temp49.
        DATA temp50 LIKE LINE OF lt_section.
      DATA lv_row TYPE i.
      FIELD-SYMBOLS <temp21> LIKE LINE OF lt_width.
      DATA temp22 LIKE sy-tabix.
      FIELD-SYMBOLS <temp6> LIKE LINE OF lt_width.
      DATA temp7 LIKE sy-tabix.
      FIELD-SYMBOLS <temp17> LIKE LINE OF lt_width.
      DATA temp21 LIKE sy-tabix.
      DATA lv_pos TYPE i.
      DATA lv_section TYPE i.
        FIELD-SYMBOLS <temp51> LIKE LINE OF lt_section.
        DATA temp52 LIKE sy-tabix.
        FIELD-SYMBOLS <temp53> LIKE LINE OF lt_section.
        DATA temp54 LIKE sy-tabix.
          DATA lv_field TYPE i.
          DATA lt_field TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
          DATA lv_width LIKE LINE OF lt_width.
              DATA lv_byte TYPE x LENGTH 1.
          DATA temp55 LIKE sy-subrc.
          DATA temp56 LIKE sy-tabix.
            FIELD-SYMBOLS <temp57> LIKE LINE OF lt_field.
            DATA temp58 LIKE sy-tabix.
              FIELD-SYMBOLS <temp59> LIKE LINE OF lt_field.
              DATA temp60 LIKE sy-tabix.
              FIELD-SYMBOLS <temp61> LIKE LINE OF lt_field.
              DATA temp62 LIKE sy-tabix.
              FIELD-SYMBOLS <temp63> LIKE LINE OF lt_field.
              DATA temp64 LIKE sy-tabix.
    DATA lv_prev TYPE string.
    DATA temp65 TYPE i.
      DATA temp66 TYPE i.

    IF offset <= 0 OR offset >= xstrlen( mv_content ).
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: the cross-reference of the file is damaged`.
    ENDIF.

    IF text( off = offset len = 4 ) = `xref`.
      " a table: sections of a first number and a count, 20 bytes an entry
      lv_end = find_bytes( val = `trailer`
                                 off = offset ).
      IF lv_end < 0.
        RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
          EXPORTING
            val = `PDF: the cross-reference table has no trailer`.
      ENDIF.
      lt_token = tokens( text( off = offset + 4 len = lv_end - offset - 4 ) ).
      lv_index = 1.
      WHILE lv_index + 1 <= lines( lt_token ).
        temp39 = sy-tabix.
        READ TABLE lt_token INDEX lv_index ASSIGNING <temp38>.
        sy-tabix = temp39.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_num = <temp38>-text.
        temp41 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 1 ASSIGNING <temp40>.
        sy-tabix = temp41.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_count = <temp40>-text.
        lv_index = lv_index + 2.
        DO lv_count TIMES.
          IF lv_index + 2 > lines( lt_token ).
            EXIT.
          ENDIF.
          " a newer section came first: it wins
          temp17 = sy-tabix.
          READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp16>.
          sy-tabix = temp17.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_kind = <temp16>-text.
          temp19 = sy-subrc.
          temp20 = sy-tabix.
          READ TABLE mt_entry WITH KEY num = lv_num TRANSPORTING NO FIELDS.
          temp18 = sy-subrc.
          sy-subrc = temp19.
          sy-tabix = temp20.
          temp1 = boolc( temp18 = 0 ).
          lv_known = temp1.
          IF lv_kind = `n` AND lv_known = abap_false.
            CLEAR ls_entry.
            ls_entry-num = lv_num.
            ls_entry-kind = 1.
            temp43 = sy-tabix.
            READ TABLE lt_token INDEX lv_index ASSIGNING <temp42>.
            sy-tabix = temp43.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ls_entry-offset = <temp42>-text.
            INSERT ls_entry INTO TABLE mt_entry.
          ELSEIF lv_kind = `f` AND lv_known = abap_false.
            CLEAR temp44.
            temp44-num = lv_num.
            temp44-kind = 0.
            INSERT temp44 INTO TABLE mt_entry.
          ENDIF.
          lv_index = lv_index + 3.
          lv_num = lv_num + 1.
        ENDDO.
      ENDWHILE.
      lv_next = find_bytes( val = `startxref`
                                  off = lv_end ).
      IF lv_next > 0.
        temp45 = lv_next - lv_end - 7.
      ELSE.
        temp45 = 4096.
      ENDIF.
      lv_trailer = text( off = lv_end + 7
                         len = temp45 ).
      " a hybrid file: a stream with the compressed objects as well
      lv_stream = dict_value( dict = lv_trailer
                                    key  = `XRefStm` ).
      IF lv_stream IS NOT INITIAL.
        temp46 = lv_stream.
        read_xref( temp46 ).
      ENDIF.
    ELSE.
      " a cross-reference stream
      ls_object = object_at( offset ).
      lv_trailer = ls_object-text.
      IF dict_value( dict = lv_trailer
                     key  = `Type` ) <> `/XRef`.
        RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
          EXPORTING
            val = `PDF: the cross-reference of the file is damaged`.
      ENDIF.
      lv_data = decode( ls_object ).
      temp47 = tokens( dict_value( dict = lv_trailer key = `W` ) ).
      LOOP AT temp47 INTO ls_w WHERE kind = `N`.
        temp48 = ls_w-text.
        INSERT temp48 INTO TABLE lt_width.
      ENDLOOP.
      lv_index_text = dict_value( dict = lv_trailer
                                        key  = `Index` ).
      IF lv_index_text IS INITIAL.
        lv_index_text = |[0 { dict_value( dict = lv_trailer key = `Size` ) }]|.
      ENDIF.
      temp49 = tokens( lv_index_text ).
      LOOP AT temp49 INTO ls_i WHERE kind = `N`.
        temp50 = ls_i-text.
        INSERT temp50 INTO TABLE lt_section.
      ENDLOOP.
      IF lines( lt_width ) <> 3.
        RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
          EXPORTING
            val = `PDF: the cross-reference stream is damaged`.
      ENDIF.
      temp22 = sy-tabix.
      READ TABLE lt_width INDEX 1 ASSIGNING <temp21>.
      sy-tabix = temp22.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp7 = sy-tabix.
      READ TABLE lt_width INDEX 2 ASSIGNING <temp6>.
      sy-tabix = temp7.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp21 = sy-tabix.
      READ TABLE lt_width INDEX 3 ASSIGNING <temp17>.
      sy-tabix = temp21.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_row = <temp21> + <temp6> + <temp17>.
      lv_pos = 0.
      lv_section = 1.
      WHILE lv_section + 1 <= lines( lt_section ).
        temp52 = sy-tabix.
        READ TABLE lt_section INDEX lv_section ASSIGNING <temp51>.
        sy-tabix = temp52.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_num = <temp51>.
        temp54 = sy-tabix.
        READ TABLE lt_section INDEX lv_section + 1 ASSIGNING <temp53>.
        sy-tabix = temp54.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_count = <temp53>.
        DO lv_count TIMES.
          IF lv_pos + lv_row > xstrlen( lv_data ).
            EXIT.
          ENDIF.
          " the fields, big-endian; a type of width 0 is 1
          CLEAR lt_field.
          LOOP AT lt_width INTO lv_width.
            lv_field = 0.
            DO lv_width TIMES.
              lv_byte = lv_data+lv_pos(1).
              lv_field = lv_field * 256 + lv_byte.
              lv_pos = lv_pos + 1.
            ENDDO.
            IF sy-tabix = 1 AND lv_width = 0.
              lv_field = 1.
            ENDIF.
            INSERT lv_field INTO TABLE lt_field.
          ENDLOOP.
          temp56 = sy-tabix.
          READ TABLE mt_entry WITH KEY num = lv_num TRANSPORTING NO FIELDS.
          temp55 = sy-subrc.
          sy-tabix = temp56.
          IF NOT temp55 = 0.
            CLEAR ls_entry.
            ls_entry-num = lv_num.
            temp58 = sy-tabix.
            READ TABLE lt_field INDEX 1 ASSIGNING <temp57>.
            sy-tabix = temp58.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ls_entry-kind = <temp57>.
            IF ls_entry-kind = 1.
              temp60 = sy-tabix.
              READ TABLE lt_field INDEX 2 ASSIGNING <temp59>.
              sy-tabix = temp60.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              ls_entry-offset = <temp59>.
            ELSEIF ls_entry-kind = 2.
              temp62 = sy-tabix.
              READ TABLE lt_field INDEX 2 ASSIGNING <temp61>.
              sy-tabix = temp62.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              ls_entry-stream = <temp61>.
              temp64 = sy-tabix.
              READ TABLE lt_field INDEX 3 ASSIGNING <temp63>.
              sy-tabix = temp64.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              ls_entry-index = <temp63>.
            ENDIF.
            INSERT ls_entry INTO TABLE mt_entry.
          ENDIF.
          lv_num = lv_num + 1.
        ENDDO.
        lv_section = lv_section + 2.
      ENDWHILE.
    ENDIF.

    IF dict_value( dict = lv_trailer
                   key  = `Encrypt` ) IS NOT INITIAL.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `PDF: an encrypted file cannot be imported`.
    ENDIF.
    IF mv_root = 0.
      mv_root = ref( dict_value( dict = lv_trailer
                                 key  = `Root` ) ).
    ENDIF.
    " an incremental update: the sections before it
    lv_prev = dict_value( dict = lv_trailer
                                key  = `Prev` ).
    temp65 = lv_prev.
    IF lv_prev IS NOT INITIAL AND temp65 <> offset.
      temp66 = lv_prev.
      read_xref( temp66 ).
    ENDIF.

  ENDMETHOD.

  METHOD object_at.

    DATA lv_hex TYPE string.

    " n g obj, the value, then stream or endobj
    DATA lv_stream TYPE i.
    DATA lv_end TYPE i.
    DATA lv_head TYPE string.
    DATA lv_obj TYPE i.
    DATA lv_start TYPE i.
      DATA lv_dict_length TYPE i.
      DATA lv_data TYPE i.
      DATA lv_length_text TYPE string.
      DATA lv_length TYPE i.
        DATA lv_endstream TYPE i.
      DATA lv_value_length TYPE i.
    lv_stream = find_bytes( val = `stream`
                                  off = offset ).
    lv_end = find_bytes( val = `endobj`
                               off = offset ).
    IF lv_end < 0.
      lv_end = xstrlen( mv_content ).
    ENDIF.
    lv_head = text( off = offset
                          len = nmin( val1 = 64
                                      val2 = lv_end - offset ) ).
    lv_obj = find( val = lv_head
                         sub = `obj` ).
    IF lv_obj < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = |PDF: there is no object at { offset }|.
    ENDIF.
    lv_start = offset + lv_obj + 3.

    IF lv_stream >= 0 AND lv_stream < lv_end.
      result-is_stream = abap_true.
      result-text = text( off = lv_start
                          len = lv_stream - lv_start ).
      lv_dict_length = lv_stream - lv_start.
      lv_hex = mv_content+lv_start(lv_dict_length).
      result-hex = lv_hex.
      " the data starts after the end of the line of the keyword
      lv_data = lv_stream + 6.
      IF text( off = lv_data len = 1 ) = |\r|.
        lv_data = lv_data + 1.
      ENDIF.
      IF text( off = lv_data len = 1 ) = |\n|.
        lv_data = lv_data + 1.
      ENDIF.
      lv_length_text = resolve( dict_value( dict = result-text
                                                  key  = `Length` ) ).
      lv_length_text = condense( lv_length_text ).
      IF lv_length_text CO `0123456789` AND lv_length_text IS NOT INITIAL.
        lv_length = lv_length_text.
      ENDIF.
      IF lv_length <= 0 OR lv_data + lv_length > xstrlen( mv_content ).
        " a wrong length: up to endstream
        lv_endstream = find_bytes( val = `endstream`
                                         off = lv_data ).
        lv_length = lv_endstream - lv_data.
      ENDIF.
      result-data = mv_content+lv_data(lv_length).
    ELSE.
      result-text = text( off = lv_start
                          len = lv_end - lv_start ).
      lv_value_length = lv_end - lv_start.
      lv_hex = mv_content+lv_start(lv_value_length).
      result-hex = lv_hex.
    ENDIF.

  ENDMETHOD.

  METHOD object.

    DATA lv_first TYPE i.

    FIELD-SYMBOLS <entry> TYPE zabaputil_cl_util_pdf_reader=>ty_s_entry.
    DATA ls_stream TYPE zabaputil_cl_util_pdf_reader=>ty_s_object.
    DATA lv_data TYPE xstring.
    DATA lt_head TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA lv_pair TYPE zabaputil_cl_util_pdf_reader=>ty_s_entry-index.
    DATA temp67 TYPE i.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_head.
    DATA temp24 LIKE sy-tabix.
    DATA lv_off TYPE i.
    DATA lv_next TYPE i.
      DATA temp68 TYPE i.
      FIELD-SYMBOLS <temp25> LIKE LINE OF lt_head.
      DATA temp26 LIKE sy-tabix.
    DATA lv_hex TYPE string.
    DATA lv_object_length TYPE i.
    READ TABLE mt_entry WITH KEY num = num ASSIGNING <entry>.
    IF sy-subrc <> 0 OR <entry>-kind = 0.
      result-text = `null`.
      result-hex = zabaputil_cl_util_pdf_writer=>hex( `null` ).
      RETURN.
    ENDIF.
    IF <entry>-kind = 1.
      result = object_at( <entry>-offset ).
      RETURN.
    ENDIF.

    " in an object stream: pairs of number and offset, then the objects
    ls_stream = object( <entry>-stream ).
    lv_data = decode( ls_stream ).
    lv_first = dict_value( dict = ls_stream-text
                           key  = `First` ).
    lt_head = tokens( text_of( data = lv_data
                                     off  = 0
                                     len  = lv_first ) ).
    lv_pair = <entry>-index * 2 + 1.
    IF lv_pair + 1 > lines( lt_head ).
      result-text = `null`.
      result-hex = zabaputil_cl_util_pdf_writer=>hex( `null` ).
      RETURN.
    ENDIF.
    temp24 = sy-tabix.
    READ TABLE lt_head INDEX lv_pair + 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp67 = <temp23>-text.
    lv_off = lv_first + temp67.
    lv_next = xstrlen( lv_data ).
    IF lv_pair + 3 <= lines( lt_head ).
      temp26 = sy-tabix.
      READ TABLE lt_head INDEX lv_pair + 3 ASSIGNING <temp25>.
      sy-tabix = temp26.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp68 = <temp25>-text.
      lv_next = lv_first + temp68.
    ENDIF.
    result-text = text_of( data = lv_data
                           off  = lv_off
                           len  = lv_next - lv_off ).
    lv_object_length = lv_next - lv_off.
    lv_hex = lv_data+lv_off(lv_object_length).
    result-hex = lv_hex.

  ENDMETHOD.

  METHOD decode.

    DATA lv_row     TYPE i.
    DATA lv_columns TYPE i.
    DATA lv_filter TYPE string.
    DATA lv_parms TYPE string.
    DATA temp69 TYPE i.
    DATA lt_prev TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lt_now TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA lt_out TYPE string_table.
    DATA lv_x TYPE x LENGTH 1.
    DATA lv_filter_type TYPE i.
    DATA lv_value TYPE i.
    DATA lv_a TYPE i.
    DATA lv_b TYPE i.
    DATA lv_c TYPE i.
    DATA lv_pos TYPE i.
      DATA lv_line TYPE string.
        DATA temp70 TYPE i.
          FIELD-SYMBOLS <temp27> LIKE LINE OF lt_now.
          DATA temp28 LIKE sy-tabix.
        FIELD-SYMBOLS <temp71> LIKE LINE OF lt_prev.
        DATA temp72 LIKE sy-tabix.
        DATA temp73 TYPE i.
          FIELD-SYMBOLS <temp29> LIKE LINE OF lt_prev.
          DATA temp30 LIKE sy-tabix.
            DATA lv_p TYPE i.

    result = object-data.
    lv_filter = dict_value( dict = object-text
                                  key  = `Filter` ).
    IF lv_filter IS INITIAL.
      RETURN.
    ENDIF.
    lv_filter = condense( replace( val  = replace( val = lv_filter sub = `[` with = `` )
                                   sub  = `]`
                                   with = `` ) ).
    IF lv_filter <> `/FlateDecode`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = |PDF: a stream with the filter { lv_filter } cannot be read|.
    ENDIF.
    result = zabaputil_cl_util_pdf_context=>zlib_decompress( result ).

    " a PNG predictor: every row starts with its filter byte
    lv_parms = dict_value( dict = object-text
                                 key  = `DecodeParms` ).
    lv_parms = condense( replace( val  = replace( val = lv_parms sub = `[` with = `` )
                                  sub  = `]`
                                  with = `` ) ).
    temp69 = dict_value( dict = lv_parms key = `Predictor` ).
    IF lv_parms IS INITIAL OR dict_value( dict = lv_parms key = `Predictor` ) IS INITIAL
        OR temp69 < 10.
      RETURN.
    ENDIF.
    lv_columns = 1.
    IF dict_value( dict = lv_parms key = `Columns` ) IS NOT INITIAL.
      lv_columns = dict_value( dict = lv_parms key = `Columns` ).
    ENDIF.
    DO lv_columns TIMES.
      INSERT 0 INTO TABLE lt_prev.
    ENDDO.
    lv_pos = 0.
    WHILE lv_pos + 1 + lv_columns <= xstrlen( result ).
      lv_x = result+lv_pos(1).
      lv_filter_type = lv_x.
      lv_pos = lv_pos + 1.
      CLEAR lt_now.
      CLEAR lv_line.
      lv_row = 0.
      WHILE lv_row < lv_columns.
        lv_x = result+lv_pos(1).
        lv_value = lv_x.
        IF lv_row > 0.
          temp28 = sy-tabix.
          READ TABLE lt_now INDEX lv_row ASSIGNING <temp27>.
          sy-tabix = temp28.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp70 = <temp27>.
        ELSE.
          temp70 = 0.
        ENDIF.
        lv_a = temp70.
        temp72 = sy-tabix.
        READ TABLE lt_prev INDEX lv_row + 1 ASSIGNING <temp71>.
        sy-tabix = temp72.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_b = <temp71>.
        IF lv_row > 0.
          temp30 = sy-tabix.
          READ TABLE lt_prev INDEX lv_row ASSIGNING <temp29>.
          sy-tabix = temp30.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp73 = <temp29>.
        ELSE.
          temp73 = 0.
        ENDIF.
        lv_c = temp73.
        CASE lv_filter_type.
          WHEN 1.
            lv_value = lv_value + lv_a.
          WHEN 2.
            lv_value = lv_value + lv_b.
          WHEN 3.
            lv_value = lv_value + ( lv_a + lv_b ) DIV 2.
          WHEN 4.
            lv_p = lv_a + lv_b - lv_c.
            IF abs( lv_p - lv_a ) <= abs( lv_p - lv_b ) AND abs( lv_p - lv_a ) <= abs( lv_p - lv_c ).
              lv_value = lv_value + lv_a.
            ELSEIF abs( lv_p - lv_b ) <= abs( lv_p - lv_c ).
              lv_value = lv_value + lv_b.
            ELSE.
              lv_value = lv_value + lv_c.
            ENDIF.
        ENDCASE.
        lv_value = lv_value MOD 256.
        INSERT lv_value INTO TABLE lt_now.
        lv_x = lv_value.
        lv_line = lv_line && lv_x.
        lv_pos = lv_pos + 1.
        lv_row = lv_row + 1.
      ENDWHILE.
      INSERT lv_line INTO TABLE lt_out.
      lt_prev = lt_now.
    ENDWHILE.
    result = concat_lines_of( lt_out ).

  ENDMETHOD.

  METHOD resolve.

    DATA lv_num TYPE i.
    lv_num = ref( val ).
    IF lv_num = 0.
      result = val.
      RETURN.
    ENDIF.
    result = condense( object( lv_num )-text ).

  ENDMETHOD.

  METHOD collect_pages.
    DATA lv_text TYPE zabaputil_cl_util_pdf_reader=>ty_s_object-text.
    DATA lv_type TYPE string.
    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp74> LIKE LINE OF lt_token.
      DATA temp75 LIKE sy-tabix.
      FIELD-SYMBOLS <temp31> LIKE LINE OF lt_token.
      DATA temp32 LIKE sy-tabix.
        DATA temp76 TYPE i.
        FIELD-SYMBOLS <temp33> LIKE LINE OF lt_token.
        DATA temp34 LIKE sy-tabix.

    " a tree that points back at itself must not be followed for ever
    IF depth > 32 OR num = 0.
      RETURN.
    ENDIF.
    lv_text = object( num )-text.
    lv_type = dict_value( dict = lv_text
                                key  = `Type` ).
    IF lv_type = `/Page`.
      INSERT num INTO TABLE mt_page.
      RETURN.
    ENDIF.
    lt_token = tokens( resolve( dict_value( dict = lv_text
                                                  key  = `Kids` ) ) ).
    lv_index = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      temp75 = sy-tabix.
      READ TABLE lt_token INDEX lv_index ASSIGNING <temp74>.
      sy-tabix = temp75.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp74>-kind = `N`.
        temp32 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp31>.
        sy-tabix = temp32.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <temp74>-kind = `N` AND <temp31>-text = `R`.
        temp34 = sy-tabix.
        READ TABLE lt_token INDEX lv_index ASSIGNING <temp33>.
        sy-tabix = temp34.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp76 = <temp33>-text.
        collect_pages( num   = temp76
                       depth = depth + 1 ).
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD inherited.

    DATA lv_num LIKE num.
      DATA lv_text TYPE zabaputil_cl_util_pdf_reader=>ty_s_object-text.
    lv_num = num.
    DO 32 TIMES.
      lv_text = object( lv_num )-text.
      result = dict_value( dict = lv_text
                           key  = key ).
      IF result IS NOT INITIAL.
        RETURN.
      ENDIF.
      lv_num = ref( dict_value( dict = lv_text
                                key  = `Parent` ) ).
      IF lv_num = 0.
        RETURN.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD renumber.

    DATA lt_part TYPE string_table.
    DATA lv_last TYPE i.
    DATA ls_map  TYPE ty_s_map.

    " every n g R: the number in the new file, a new one for an object
    " not copied yet
    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp77> LIKE LINE OF lt_token.
      DATA temp78 LIKE sy-tabix.
      FIELD-SYMBOLS <temp35> LIKE LINE OF lt_token.
      DATA temp36 LIKE sy-tabix.
      FIELD-SYMBOLS <temp8> LIKE LINE OF lt_token.
      DATA temp9 LIKE sy-tabix.
        DATA temp79 TYPE i.
        FIELD-SYMBOLS <temp37> LIKE LINE OF lt_token.
        DATA temp38 LIKE sy-tabix.
        DATA lv_old LIKE temp79.
        DATA temp80 LIKE sy-subrc.
          FIELD-SYMBOLS <temp81> LIKE LINE OF mt_map.
          DATA temp82 LIKE sy-tabix.
        DATA lv_from TYPE zabaputil_cl_util_pdf_reader=>ty_s_token-off.
        FIELD-SYMBOLS <temp39> LIKE LINE OF lt_token.
        DATA temp40 LIKE sy-tabix.
        DATA lv_to TYPE zabaputil_cl_util_pdf_reader=>ty_s_token-off.
        FIELD-SYMBOLS <temp41> LIKE LINE OF lt_token.
        DATA temp42 LIKE sy-tabix.
        DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    lt_token = tokens( text ).
    lv_index = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      temp78 = sy-tabix.
      READ TABLE lt_token INDEX lv_index ASSIGNING <temp77>.
      sy-tabix = temp78.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp77>-kind = `N`.
        temp36 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 1 ASSIGNING <temp35>.
        sy-tabix = temp36.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <temp77>-kind = `N` AND <temp35>-kind = `N`.
        temp9 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp8>.
        sy-tabix = temp9.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <temp77>-kind = `N` AND <temp35>-kind = `N` AND <temp8>-text = `R`.
        temp38 = sy-tabix.
        READ TABLE lt_token INDEX lv_index ASSIGNING <temp37>.
        sy-tabix = temp38.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp79 = <temp37>-text.
        lv_old = temp79.
        READ TABLE mt_map WITH KEY old = lv_old TRANSPORTING NO FIELDS.
        temp80 = sy-subrc.
        IF temp80 = 0.
          temp82 = sy-tabix.
          READ TABLE mt_map WITH KEY old = lv_old ASSIGNING <temp81>.
          sy-tabix = temp82.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          ls_map = <temp81>.
        ELSE.
          ls_map-old = lv_old.
          ls_map-new = writer->reserve( ).
          INSERT ls_map INTO TABLE mt_map.
          INSERT ls_map INTO TABLE mt_queue.
        ENDIF.
        temp40 = sy-tabix.
        READ TABLE lt_token INDEX lv_index ASSIGNING <temp39>.
        sy-tabix = temp40.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_from = <temp39>-off.
        temp42 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp41>.
        sy-tabix = temp42.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_to = <temp41>-off + 1.
        temp1 = substring( val = hex off = lv_last * 2 len = ( lv_from - lv_last ) * 2 ).
        INSERT temp1 INTO TABLE lt_part.
        INSERT zabaputil_cl_util_pdf_writer=>hex( |{ ls_map-new } 0 R| ) INTO TABLE lt_part.
        lv_last = lv_to.
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
    temp2 = substring( val = hex off = lv_last * 2 ).
    INSERT temp2 INTO TABLE lt_part.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

  METHOD write.

    DATA lt_data  TYPE string_table.
    DATA lv_hex   TYPE string.

    DATA lv_page LIKE LINE OF mt_page.
    FIELD-SYMBOLS <temp43> LIKE LINE OF mt_page.
    DATA temp44 LIKE sy-tabix.
    DATA lv_contents TYPE string.
    DATA lt_token TYPE zabaputil_cl_util_pdf_reader=>ty_t_token.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp83> LIKE LINE OF lt_token.
      DATA temp84 LIKE sy-tabix.
      FIELD-SYMBOLS <temp45> LIKE LINE OF lt_token.
      DATA temp46 LIKE sy-tabix.
        DATA temp85 TYPE i.
        FIELD-SYMBOLS <temp47> LIKE LINE OF lt_token.
        DATA temp48 LIKE sy-tabix.
        DATA ls_content TYPE zabaputil_cl_util_pdf_reader=>ty_s_object.
    DATA lv_content TYPE xstring.
    DATA lv_resources TYPE string.
    DATA lv_resources_hex TYPE string.
      DATA ls_next LIKE LINE OF mt_queue.
      FIELD-SYMBOLS <temp49> LIKE LINE OF mt_queue.
      DATA temp50 LIKE sy-tabix.
      DATA ls_object TYPE zabaputil_cl_util_pdf_reader=>ty_s_object.
      DATA lv_type TYPE string.
        DATA lv_bytes TYPE string.
    DATA temp86 TYPE xstring.
    DATA lv_resources_text TYPE string.
    temp44 = sy-tabix.
    READ TABLE mt_page INDEX mv_page ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_page = <temp43>.

    " the content: one stream or several, decoded and joined
    lv_contents = dict_value( dict = object( lv_page )-text
                                    key  = `Contents` ).
    lt_token = tokens( resolve( lv_contents ) ).
    IF ref( lv_contents ) > 0 AND object( ref( lv_contents ) )-is_stream = abap_true.
      lt_token = tokens( lv_contents ).
    ENDIF.
    lv_index = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      temp84 = sy-tabix.
      READ TABLE lt_token INDEX lv_index ASSIGNING <temp83>.
      sy-tabix = temp84.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp83>-kind = `N`.
        temp46 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 2 ASSIGNING <temp45>.
        sy-tabix = temp46.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <temp83>-kind = `N` AND <temp45>-text = `R`.
        temp48 = sy-tabix.
        READ TABLE lt_token INDEX lv_index ASSIGNING <temp47>.
        sy-tabix = temp48.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp85 = <temp47>-text.
        ls_content = object( temp85 ).
        IF ls_content-is_stream = abap_true.
          lv_hex = decode( ls_content ).
          INSERT lv_hex INTO TABLE lt_data.
          INSERT zabaputil_cl_util_pdf_writer=>hex( |\n| ) INTO TABLE lt_data.
        ENDIF.
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
    lv_content = concat_lines_of( lt_data ).

    " the resources, of the page or the pages above it, with what they
    " refer to - copied with new numbers
    lv_resources = inherited( num = lv_page
                                    key = `Resources` ).
    IF ref( lv_resources ) > 0.
      lv_resources = condense( object( ref( lv_resources ) )-text ).
    ENDIF.
    IF lv_resources IS INITIAL.
      lv_resources = `<< >>`.
    ENDIF.
    CLEAR mt_map.
    CLEAR mt_queue.
    lv_resources_hex = renumber( hex    = zabaputil_cl_util_pdf_writer=>hex( lv_resources )
                                       text   = lv_resources
                                       writer = writer ).

    WHILE mt_queue IS NOT INITIAL.
      temp50 = sy-tabix.
      READ TABLE mt_queue INDEX 1 ASSIGNING <temp49>.
      sy-tabix = temp50.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_next = <temp49>.
      DELETE mt_queue INDEX 1.
      ls_object = object( ls_next-old ).
      " the page tree is not copied: a page of the old file is no page here
      lv_type = dict_value( dict = ls_object-text
                                  key  = `Type` ).
      IF lv_type = `/Page` OR lv_type = `/Pages` OR lv_type = `/Catalog`.
        writer->set_raw( id  = ls_next-new
                         hex = zabaputil_cl_util_pdf_writer=>hex( `null` ) ).
        CONTINUE.
      ENDIF.
      lv_hex = renumber( hex    = ls_object-hex
                         text   = ls_object-text
                         writer = writer ).
      IF ls_object-is_stream = abap_true.
        lv_bytes = ls_object-data.
        lv_hex = lv_hex && zabaputil_cl_util_pdf_writer=>hex( |stream\n| ) && lv_bytes &&
                 zabaputil_cl_util_pdf_writer=>hex( |\nendstream| ).
      ENDIF.
      writer->set_raw( id  = ls_next-new
                       hex = lv_hex ).
    ENDWHILE.

    " the form, in the size of the page; its resources as copied
    temp86 = lv_resources_hex.
    lv_resources_text = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( temp86 ).
    result = writer->add_stream( dict    = |/Type /XObject /Subtype /Form /BBox { mv_box } /Resources { lv_resources_text }|
                                 content = lv_content ).

  ENDMETHOD.

ENDCLASS.
