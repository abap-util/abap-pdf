CLASS ltcl_bidi DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " The texts are code points in hex, so that this source is ASCII: 05D0
    " and up Hebrew, 0621 and up Arabic, FB50 and FE70 and up the forms of
    " the Arabic letters. What is expected was compared out of band with
    " the reference implementations unicode-bidi (the order) and
    " arabic-reshaper (the forms).

    METHODS detects_rtl                 FOR TESTING.
    METHODS direction_of_a_paragraph    FOR TESTING.
    METHODS latin_untouched             FOR TESTING.
    METHODS pieces_of_a_line            FOR TESTING.
    METHODS hebrew_word                 FOR TESTING.
    METHODS latin_line                  FOR TESTING.
    METHODS hebrew_line                 FOR TESTING.
    METHODS number_formats              FOR TESTING.
    METHODS brackets_mirrored           FOR TESTING.
    METHODS brackets_pair               FOR TESTING.
    METHODS brackets_after_rtl          FOR TESTING.
    METHODS arabic_number               FOR TESTING.
    METHODS mark_sets_direction         FOR TESTING.
    METHODS vowel_marks                 FOR TESTING.
    METHODS trailing_blank              FOR TESTING.
    METHODS shape_joins                 FOR TESTING.
    METHODS shape_lam_alef              FOR TESTING.
    METHODS shape_right_joining         FOR TESTING.
    METHODS shape_marks_transparent     FOR TESTING.
    METHODS shape_tatweel               FOR TESTING.
    METHODS shape_zwnj                  FOR TESTING.
    METHODS shape_persian               FOR TESTING.
    METHODS shape_mixed                 FOR TESTING.

    "! The text of code points, four hex digits each
    METHODS text
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The code points of a text, four hex digits each
    METHODS codes
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_bidi IMPLEMENTATION.

  METHOD text.

    DATA lv_x TYPE x LENGTH 2.
    DATA lv_i TYPE i.

    DATA lt_code TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_code LIKE LINE OF lt_code.
    SPLIT val AT ` ` INTO TABLE lt_code.
    LOOP AT lt_code INTO lv_code.
      lv_x = lv_code.
      lv_i = lv_x.
      result = result && zabaputil_cl_util_pdf_font_std=>char( lv_i ).
    ENDLOOP.

  ENDMETHOD.

  METHOD codes.

    DATA lt_code TYPE string_table.

    DATA temp1 TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_code LIKE LINE OF temp1.
    temp1 = zabaputil_cl_util_pdf_context=>c_get_codepoints( val ).
    LOOP AT temp1 INTO lv_code.
      INSERT zabaputil_cl_util_pdf_writer=>hex_word( lv_code ) INTO TABLE lt_code.
    ENDLOOP.
    result = concat_lines_of( table = lt_code
                              sep   = ` ` ).

  ENDMETHOD.

  METHOD detects_rtl.
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>has_rtl( `Invoice 4711 (ACME)` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>has_rtl( `` ) ).
    " an umlaut, a Greek and a Cyrillic letter, the euro sign
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>has_rtl( text( `00FC 03A9 0416 20AC` ) ) ).
    " Hebrew, Arabic, a form of an Arabic letter, the mark of the direction
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>has_rtl( text( `0061 05D0` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>has_rtl( text( `0633` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>has_rtl( text( `FEB3` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>has_rtl( zabaputil_cl_util_pdf_bidi=>mark( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `200F`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>mark( ) ) ).
  ENDMETHOD.

  METHOD direction_of_a_paragraph.
    " the first letter decides; digits and punctuation in front do not
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>is_rtl( text( `05E9 0020 0061` ) ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>is_rtl( text( `0031 0032 002E 0020 0633 0020 0061` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>is_rtl( text( `0061 0020 05E9` ) ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>is_rtl( `abc` ) ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_pdf_bidi=>is_rtl( `123` ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_pdf_bidi=>is_rtl( text( `200F 0061` ) ) ).
  ENDMETHOD.

  METHOD latin_untouched.
    " a text without Hebrew or Arabic is what it was, to the character
    DATA lv_text TYPE string.
    lv_text = `Total (net): 1,234.50 EUR - 15% [a] <b>  `.
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabaputil_cl_util_pdf_bidi=>visual( lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_text ) ).
    cl_abap_unit_assert=>assert_equals( exp = lv_text
                                        act = zabaputil_cl_util_pdf_bidi=>plain( lv_text ) ).
  ENDMETHOD.

  METHOD hebrew_word.
    " a Hebrew word is drawn from its last letter on
    cl_abap_unit_assert=>assert_equals( exp = `05DD 05D5 05DC 05E9`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `05E9 05DC 05D5 05DD` ) ) ) ).
  ENDMETHOD.

  METHOD latin_line.
    " a Hebrew word in a line from left to right: turned where it stands
    cl_abap_unit_assert=>assert_equals( exp = `0061 0062 0063 0020 05DD 05D5 05DC 05E9 0020 0064 0065 0066`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0061 0062 0063 0020 05E9 05DC 05D5 05DD 0020 0064 0065 0066` ) ) ) ).
  ENDMETHOD.

  METHOD hebrew_line.
    " a line from right to left: the number and the Latin word keep their order
    cl_abap_unit_assert=>assert_equals( exp = `0061 0062 0063 0020 0031 0032 0033 0020 05DD 05D5 05DC 05E9`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `05E9 05DC 05D5 05DD 0020 0031 0032 0033 0020 0061 0062 0063` ) ) ) ).
  ENDMETHOD.

  METHOD number_formats.
    " a number with its separators and its percent is one piece; a sign in
    " front of it is not, and ends up behind it - as the standard has it
    cl_abap_unit_assert=>assert_equals( exp = `05D7 05E9 0020 0031 0035 0025 0020 0035 002D 0020 0031 002C 0032 0033 0034 002E 0035 0030 0020 05DA 05E1`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `05E1 05DA 0020 0031 002C 0032 0033 0034 002E 0035 0030 0020 002D 0035 0020 0031 0035 0025 0020 05E9 05D7` ) ) ) ).
  ENDMETHOD.

  METHOD brackets_mirrored.
    " brackets around Latin in a Hebrew line open the other way and stay around it
    cl_abap_unit_assert=>assert_equals( exp = `05DD 05DC 05D5 05E2 0020 0028 0061 0062 0063 0029 0020 05DD 05D5 05DC 05E9`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `05E9 05DC 05D5 05DD 0020 0028 0061 0062 0063 0029 0020 05E2 05D5 05DC 05DD` ) ) ) ).
  ENDMETHOD.

  METHOD brackets_pair.
    " a pair of brackets around Hebrew in a Latin line: both with the Hebrew
    cl_abap_unit_assert=>assert_equals( exp = `0061 0062 0063 0020 0028 05DD 05D5 05DC 05E9 0029 0020 0064 0065 0066`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0061 0062 0063 0020 0028 05E9 05DC 05D5 05DD 0029 0020 0064 0065 0066` ) ) ) ).
  ENDMETHOD.

  METHOD brackets_after_rtl.
    " brackets around Arabic behind Arabic belong to the run from right to left
    cl_abap_unit_assert=>assert_equals( exp = `0053 0041 0050 0020 0028 0627 0628 062D 0631 0645 0029 0020 0627 0644`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0053 0041 0050 0020 0644 0627 0020 0028 0645 0631 062D 0628 0627 0029` ) ) ) ).
  ENDMETHOD.

  METHOD arabic_number.
    " after an Arabic letter a number is an Arabic number: its parts turn at the hyphen
    cl_abap_unit_assert=>assert_equals( exp = `0032 0030 002D 0031 0030 0020 0645 0642 0631`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0631 0642 0645 0020 0031 0030 002D 0032 0030` ) ) ) ).
  ENDMETHOD.

  METHOD mark_sets_direction.
    " a mark in front makes a line that starts with Latin one from right to left
    cl_abap_unit_assert=>assert_equals( exp = `05DD 05D5 05DC 05E9 0020 0061 0062 0063`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `200F 0061 0062 0063 0020 05E9 05DC 05D5 05DD` ) ) ) ).
  ENDMETHOD.

  METHOD vowel_marks.
    " turned around, the vowel marks still follow their letter
    cl_abap_unit_assert=>assert_equals( exp = `062F 0645 064E 0651 062D 064E 0645 064F`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0645 064F 062D 064E 0645 064E 0651 062F` ) ) ) ).
  ENDMETHOD.

  METHOD trailing_blank.
    " a blank at the end stays at the end of the line
    cl_abap_unit_assert=>assert_equals( exp = `0061 0062 0063 0020 05DD 05D5 05DC 05E9 0020`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>visual( text( `0061 0062 0063 0020 05E9 05DC 05D5 05DD 0020` ) ) ) ).
  ENDMETHOD.

  METHOD shape_joins.
    " initial, medial, final: the letters of a word join
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0643 062A 0627 0628` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FEDB FE98 FE8E FE8F`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0643 062A 0627 0628`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_lam_alef.
    " lam and alef are one glyph - isolated, and final after a letter that joins
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0644 0627 0020 0633 0644 0627 0645` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FEFB 0020 FEB3 FEFC FEE1`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0644 0627 0020 0633 0644 0627 0645`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_right_joining.
    " dal and reh join to the letter before them only
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `062F 0631 0633` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FEA9 FEAD FEB1`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `062F 0631 0633`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_marks_transparent.
    " a vowel mark between two letters does not part them
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0645 064F 062D 064E 0645 064E 0651 062F` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FEE3 064F FEA4 064E FEE4 064E 0651 FEAA`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0645 064F 062D 064E 0645 064E 0651 062F`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_tatweel.
    " a tatweel joins on both sides
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0628 0640 0628` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FE91 0640 FE90`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0628 0640 0628`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_zwnj.
    " a zero width non-joiner parts two letters
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0628 0628 200C 0628 0628` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FE91 FE90 200C FE91 FE90`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0628 0628 200C 0628 0628`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_persian.
    " the letters of Persian have forms of their own
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `067E 0698 0648 0647 0634 0020 06AF 0627 0641` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FB58 FB8B FEED FEEB FEB6 0020 FB94 FE8E FED1`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `067E 0698 0648 0647 0634 0020 06AF 0627 0641`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD shape_mixed.
    " Latin, digits and Hebrew stay what they are
    DATA lv_shaped TYPE string.
    lv_shaped = zabaputil_cl_util_pdf_bidi=>shape( text( `0053 0041 0050 0020 0034 0037 0031 0031 0020 05E9 05DC 05D5 05DD 0020 0641 0627 062A 0648 0631 0629` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0053 0041 0050 0020 0034 0037 0031 0031 0020 05E9 05DC 05D5 05DD 0020 FED3 FE8E FE97 FEEE FEAD FE93`
                                        act = codes( lv_shaped ) ).
    " shaped once more it is the same, and read as its letters it is what it was
    cl_abap_unit_assert=>assert_equals( exp = lv_shaped
                                        act = zabaputil_cl_util_pdf_bidi=>shape( lv_shaped ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0053 0041 0050 0020 0034 0037 0031 0031 0020 05E9 05DC 05D5 05DD 0020 0641 0627 062A 0648 0631 0629`
                                        act = codes( zabaputil_cl_util_pdf_bidi=>plain( lv_shaped ) ) ).
  ENDMETHOD.

  METHOD pieces_of_a_line.
    " a line of three texts - two Hebrew letters and a blank, ab, a blank
    " and a Hebrew letter: it runs from right to left, so the last text is
    " drawn first; together the pieces are the line as visual( ) has it
    DATA temp2 TYPE string_table.
    DATA lt_text LIKE temp2.
    DATA lt_piece TYPE zabaputil_cl_util_pdf_bidi=>ty_t_piece.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_piece.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_piece.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF lt_piece.
    DATA temp9 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF lt_piece.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_piece.
    DATA temp13 LIKE sy-tabix.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_piece.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_piece.
    DATA temp17 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_piece.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_piece.
    DATA temp4 LIKE sy-tabix.
    DATA temp18 TYPE string_table.
    FIELD-SYMBOLS <temp20> LIKE LINE OF lt_piece.
    DATA temp21 LIKE sy-tabix.
    DATA temp22 TYPE string_table.
    FIELD-SYMBOLS <temp24> LIKE LINE OF lt_piece.
    DATA temp25 LIKE sy-tabix.
    FIELD-SYMBOLS <temp26> LIKE LINE OF lt_piece.
    DATA temp27 LIKE sy-tabix.
    CLEAR temp2.
    INSERT text( `05D0 05D1 0020` ) INTO TABLE temp2.
    INSERT `ab` INTO TABLE temp2.
    INSERT text( `0020 05D2` ) INTO TABLE temp2.
    lt_text = temp2.
    lt_piece = zabaputil_cl_util_pdf_bidi=>pieces( lt_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_piece ) ).
    temp5 = sy-tabix.
    READ TABLE lt_piece INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = <temp4>-index ).
    temp7 = sy-tabix.
    READ TABLE lt_piece INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `05D2 0020` act = codes( <temp6>-text ) ).
    temp9 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2 act = <temp8>-index ).
    temp11 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ab` act = <temp10>-text ).
    temp13 = sy-tabix.
    READ TABLE lt_piece INDEX 3 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = <temp12>-index ).
    temp15 = sy-tabix.
    READ TABLE lt_piece INDEX 3 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0020 05D1 05D0` act = codes( <temp14>-text ) ).
    temp17 = sy-tabix.
    READ TABLE lt_piece INDEX 1 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp1>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp4 = sy-tabix.
    READ TABLE lt_piece INDEX 3 ASSIGNING <temp2>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = zabaputil_cl_util_pdf_bidi=>visual( concat_lines_of( lt_text ) )
        act = <temp16>-text && <temp1>-text && <temp2>-text ).

    " a text in the middle of a line from left to right is turned where
    " it stands, and a number in it is a piece between two of the text
    CLEAR temp18.
    INSERT `x ` INTO TABLE temp18.
    INSERT text( `05D0 0020 0031 0020 05D1` ) INTO TABLE temp18.
    INSERT ` y` INTO TABLE temp18.
    lt_text = temp18.
    lt_piece = zabaputil_cl_util_pdf_bidi=>pieces( lt_text ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( lt_piece ) ).
    temp21 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `05D1 0020 0031 0020 05D0` act = codes( <temp20>-text ) ).

    " without Hebrew or Arabic the texts are the pieces; an empty one is none
    CLEAR temp22.
    INSERT `a` INTO TABLE temp22.
    INSERT `` INTO TABLE temp22.
    INSERT `b` INTO TABLE temp22.
    lt_piece = zabaputil_cl_util_pdf_bidi=>pieces( temp22 ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_piece ) ).
    temp25 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 3 act = <temp24>-index ).
    temp27 = sy-tabix.
    READ TABLE lt_piece INDEX 2 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `b` act = <temp26>-text ).
  ENDMETHOD.

ENDCLASS.
