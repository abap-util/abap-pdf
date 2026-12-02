CLASS zabaputil_cl_util_pdf_struct DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The logical structure of a tagged document (PDF/UA): a tree of
    " elements - a document, its headings, paragraphs, tables with rows and
    " cells, figures - that says what the marks on the pages are and in
    " which order they are read. A screen reader reads the tree, not the
    " pages.
    "
    " zabaputil_cl_util_pdf has one (structure( )), switched on by
    " set_pdfua( ). The containers are opened and closed here, the content
    " is marked on the page (zabaputil_cl_util_pdf_page=>tag_begin):
    "
    "   DATA(lo_struct) = lo_pdf->structure( ).
    "   lo_struct->open( `Sect` ).
    "   lo_page->tag_begin( `H1` )->text( x = 20 y = 30 val = `Title` )->tag_end( ).
    "   lo_page->tag_begin( `P` )->text( x = 20 y = 40 val = `Text` )->tag_end( ).
    "   lo_struct->close( ).
    "
    " While it is switched off every method does nothing and returns 0, so
    " the code that writes a document is the same with and without tags.

    TYPES:
      BEGIN OF ty_s_page,
        "! a zabaputil_cl_util_pdf_page
        page TYPE REF TO object,
        "! the number of its page object in the file
        id   TYPE i,
      END OF ty_s_page.
    TYPES ty_t_page TYPE STANDARD TABLE OF ty_s_page WITH EMPTY KEY.

    "! Switch the structure on: the root of the tree, a Document, is made
    METHODS activate.

    METHODS is_active
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! A new element
    "! @parameter tag    | its standard structure type: P, H1 ... H6, Table, TR,
    "!                     TH, TD, L, LI, Lbl, LBody, Figure, Link, Sect, Div, Span, ...
    "! @parameter parent | the element it belongs to; 0 for the open one
    "! @parameter alt    | what it shows, for a reader that cannot see it - a Figure needs it
    "! @parameter scope  | of a TH: Column, Row or Both - what it is the header of
    "! @parameter lang   | its language when it is not the one of the document, `en-US`
    "! @parameter result | the element, for parent, open( ) and tag_begin( )
    METHODS add
      IMPORTING
        tag           TYPE clike
        parent        TYPE i DEFAULT 0
        alt           TYPE clike OPTIONAL
        scope         TYPE clike OPTIONAL
        lang          TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    "! Open an element: what is added from now on belongs to it, until close( )
    "! @parameter tag | a new element of this type, below the open one
    "! @parameter id  | or an element there is, from add( )
    METHODS open
      IMPORTING
        tag           TYPE clike OPTIONAL
        id            TYPE i DEFAULT 0
        alt           TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    "! Close the open element: the one that was open before is again
    METHODS close.

    "! The open element - the Document when none was opened
    METHODS current
      RETURNING
        VALUE(result) TYPE i.

    "! The structure type of an element
    METHODS tag
      IMPORTING
        id            TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! Marked content of a page is content of an element - what
    "! zabaputil_cl_util_pdf_page=>tag_begin calls
    "! @parameter id   | the element
    "! @parameter page | the page
    "! @parameter mcid | the identifier of the marked content on that page:
    "!                   0, 1, 2 ... in the order they are registered
    METHODS content
      IMPORTING
        id   TYPE i
        page TYPE REF TO object
        mcid TYPE i.

    "! An annotation of a page - a link - is content of an element
    "! @parameter id     | the element, a Link
    "! @parameter page   | the page
    "! @parameter object | the number of the annotation object
    "! @parameter key    | the StructParent of the annotation: a number no
    "!                     page and no other annotation has
    METHODS annotation
      IMPORTING
        id     TYPE i
        page   TYPE REF TO object
        object TYPE i
        key    TYPE i.

    "! Forget the annotations: a file that is written once more numbers
    "! its objects anew, and registers them again
    METHODS reset_annotations.

    "! Write the objects of the tree
    "! @parameter writer | the file
    "! @parameter t_page | every page of the document in its order, with
    "!                     the number of its object - a page's StructParents
    "!                     is its index here, from 0
    "! @parameter result | the number of the structure tree root, for the
    "!                     catalog; 0 while switched off
    METHODS write
      IMPORTING
        writer        TYPE REF TO zabaputil_cl_util_pdf_writer
        t_page        TYPE ty_t_page
      RETURNING
        VALUE(result) TYPE i.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CONSTANTS:
      BEGIN OF cs_kid,
        content    TYPE c LENGTH 1 VALUE `M`,
        element    TYPE c LENGTH 1 VALUE `E`,
        annotation TYPE c LENGTH 1 VALUE `O`,
      END OF cs_kid.

    TYPES:
      BEGIN OF ty_s_element,
        tag    TYPE string,
        parent TYPE i,
        alt    TYPE string,
        scope  TYPE string,
        lang   TYPE string,
        object TYPE i,
        kids   TYPE string,
      END OF ty_s_element.
    TYPES:
      BEGIN OF ty_s_kid,
        element TYPE i,
        kind    TYPE c LENGTH 1,
        page    TYPE REF TO object,
        "! the identifier of marked content, the number of an annotation
        "! object, or the child element
        number  TYPE i,
        key     TYPE i,
      END OF ty_s_kid.

    " the row index is the element
    DATA mt_element TYPE STANDARD TABLE OF ty_s_element WITH EMPTY KEY.
    DATA mt_kid     TYPE STANDARD TABLE OF ty_s_kid WITH EMPTY KEY.
    DATA mt_open    TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA mv_active  TYPE abap_bool.

    "! The standard structure types of PDF 1.7, each between two blanks
    CLASS-METHODS standard_types
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS zabaputil_cl_util_pdf_struct IMPLEMENTATION.

  METHOD activate.

    IF mv_active = abap_true.
      RETURN.
    ENDIF.
    mv_active = abap_true.
    INSERT VALUE #( tag = `Document` ) INTO TABLE mt_element.

  ENDMETHOD.

  METHOD is_active.

    result = mv_active.

  ENDMETHOD.

  METHOD standard_types.

    result = ` Document Part Art Sect Div BlockQuote Caption TOC TOCI Index NonStruct Private ` &&
             `P H H1 H2 H3 H4 H5 H6 L LI Lbl LBody Table TR TH TD THead TBody TFoot ` &&
             `Span Quote Note Reference BibEntry Code Link Annot Ruby RB RT RP Warichu WT WP ` &&
             `Figure Formula Form `.

  ENDMETHOD.

  METHOD add.

    IF mv_active = abap_false.
      RETURN.
    ENDIF.

    DATA(lv_tag) = condense( CONV string( tag ) ).
    " a type of its own would need a role map - there is none; h1 is not H1
    IF lv_tag IS INITIAL OR lv_tag CA ` ` OR find( val  = standard_types( )
                                                   sub  = | { lv_tag } |
                                                   case = abap_true ) < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = |PDF: { lv_tag } is no standard structure type|.
    ENDIF.

    DATA(lv_parent) = parent.
    IF lv_parent < 1 OR lv_parent > lines( mt_element ).
      lv_parent = current( ).
    ENDIF.

    INSERT VALUE #( tag    = lv_tag
                    parent = lv_parent
                    alt    = alt
                    scope  = scope
                    lang   = lang ) INTO TABLE mt_element.
    result = lines( mt_element ).
    INSERT VALUE #( element = lv_parent
                    kind    = cs_kid-element
                    number  = result ) INTO TABLE mt_kid.

  ENDMETHOD.

  METHOD open.

    IF mv_active = abap_false.
      RETURN.
    ENDIF.

    result = id.
    IF result < 1 OR result > lines( mt_element ).
      result = add( tag = tag
                    alt = alt ).
    ENDIF.
    INSERT result INTO TABLE mt_open.

  ENDMETHOD.

  METHOD close.

    IF mt_open IS NOT INITIAL.
      DELETE mt_open INDEX lines( mt_open ).
    ENDIF.

  ENDMETHOD.

  METHOD current.

    IF mv_active = abap_false.
      RETURN.
    ENDIF.
    result = 1.
    IF mt_open IS NOT INITIAL.
      result = mt_open[ lines( mt_open ) ].
    ENDIF.

  ENDMETHOD.

  METHOD tag.

    IF id >= 1 AND id <= lines( mt_element ).
      result = mt_element[ id ]-tag.
    ENDIF.

  ENDMETHOD.

  METHOD content.

    IF mv_active = abap_false OR id < 1 OR id > lines( mt_element ).
      RETURN.
    ENDIF.
    INSERT VALUE #( element = id
                    kind    = cs_kid-content
                    page    = page
                    number  = mcid ) INTO TABLE mt_kid.

  ENDMETHOD.

  METHOD annotation.

    IF mv_active = abap_false OR id < 1 OR id > lines( mt_element ).
      RETURN.
    ENDIF.
    INSERT VALUE #( element = id
                    kind    = cs_kid-annotation
                    page    = page
                    number  = object
                    key     = key ) INTO TABLE mt_kid.

  ENDMETHOD.

  METHOD reset_annotations.

    DELETE mt_kid WHERE kind = cs_kid-annotation.

  ENDMETHOD.

  METHOD write.

    DATA lt_parent    TYPE string_table.
    DATA lv_annots    TYPE string.
    DATA lo_last      TYPE REF TO object.
    DATA lv_index     TYPE i.
    DATA lv_page_id   TYPE i.
    DATA lv_next      TYPE i.
    DATA lv_nums      TYPE string.
    DATA lv_extra     TYPE string.
    DATA lv_parent_id TYPE i.

    IF mv_active = abap_false.
      RETURN.
    ENDIF.

    " every element is referenced before it is written: by its parent, by
    " the content of its children, by the parent tree
    result = writer->reserve( ).
    LOOP AT mt_element ASSIGNING FIELD-SYMBOL(<element>).
      <element>-object = writer->reserve( ).
      CLEAR <element>-kids.
    ENDLOOP.

    " the parent tree: for every page the elements of its marked content,
    " in the order of their identifiers
    DO lines( t_page ) TIMES.
      INSERT `` INTO TABLE lt_parent.
    ENDDO.
    lv_next = lines( t_page ).

    LOOP AT mt_kid ASSIGNING FIELD-SYMBOL(<kid>).
      ASSIGN mt_element[ <kid>-element ] TO <element>.
      IF <kid>-kind = cs_kid-element.
        <element>-kids = |{ <element>-kids } { mt_element[ <kid>-number ]-object } 0 R|.
        CONTINUE.
      ENDIF.

      " the content of a page comes one after the other: the page before is the likely one
      IF <kid>-page <> lo_last.
        lv_index = 0.
        lv_page_id = 0.
        LOOP AT t_page ASSIGNING FIELD-SYMBOL(<page>).
          IF <page>-page = <kid>-page.
            lv_index = sy-tabix.
            lv_page_id = <page>-id.
            EXIT.
          ENDIF.
        ENDLOOP.
        lo_last = <kid>-page.
      ENDIF.
      " of a page that is not in the document
      IF lv_index = 0.
        CONTINUE.
      ENDIF.

      IF <kid>-kind = cs_kid-content.
        <element>-kids = |{ <element>-kids } << /Type /MCR /Pg { lv_page_id } 0 R /MCID { <kid>-number } >>|.
        ASSIGN lt_parent[ lv_index ] TO FIELD-SYMBOL(<parent>).
        <parent> = |{ <parent> } { <element>-object } 0 R|.
      ELSE.
        <element>-kids = |{ <element>-kids } << /Type /OBJR /Obj { <kid>-number } 0 R /Pg { lv_page_id } 0 R >>|.
        lv_annots = |{ lv_annots } { <kid>-key } { <element>-object } 0 R|.
        IF <kid>-key >= lv_next.
          lv_next = <kid>-key + 1.
        ENDIF.
      ENDIF.
    ENDLOOP.

    LOOP AT mt_element ASSIGNING <element>.
      lv_index = sy-tabix.
      CLEAR lv_extra.
      IF <element>-alt IS NOT INITIAL.
        lv_extra = | /Alt <{ zabaputil_cl_util_pdf_writer=>hex_utf16( <element>-alt ) }>|.
      ENDIF.
      IF <element>-lang IS NOT INITIAL.
        lv_extra = |{ lv_extra } /Lang <{ zabaputil_cl_util_pdf_writer=>hex( <element>-lang ) }>|.
      ENDIF.
      IF <element>-scope IS NOT INITIAL.
        lv_extra = |{ lv_extra } /A << /O /Table /Scope /{ <element>-scope } >>|.
      ENDIF.
      " the Document belongs to the root
      lv_parent_id = result.
      IF lv_index > 1.
        lv_parent_id = mt_element[ <element>-parent ]-object.
      ENDIF.
      writer->set_object( id  = <element>-object
                          val = |<< /Type /StructElem /S /{ <element>-tag } /P { lv_parent_id } 0 R | &&
                                |/K [{ <element>-kids } ]{ lv_extra } >>| ).
    ENDLOOP.

    LOOP AT lt_parent ASSIGNING <parent>.
      lv_nums = |{ lv_nums } { sy-tabix - 1 } [{ <parent> } ]|.
    ENDLOOP.
    DATA(lv_tree) = writer->add_object( |<< /Nums [{ lv_nums }{ lv_annots } ] >>| ).

    writer->set_object( id  = result
                        val = |<< /Type /StructTreeRoot /K [ { mt_element[ 1 ]-object } 0 R ] | &&
                              |/ParentTree { lv_tree } 0 R /ParentTreeNextKey { lv_next } >>| ).

  ENDMETHOD.

ENDCLASS.
