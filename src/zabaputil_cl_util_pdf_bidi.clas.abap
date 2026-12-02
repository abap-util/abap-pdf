CLASS zabaputil_cl_util_pdf_bidi DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " Hebrew and Arabic: text that is written from right to left, in a
    " line that is drawn from left to right.
    "
    " A text is kept in the order it is read in (logical order). To draw
    " a line of it, visual( ) puts it into the order of the page - the
    " Unicode Bidirectional Algorithm (UAX #9) without its explicit
    " embeddings: the direction of the line from its first strong
    " character, numbers and Latin words left to right inside a
    " right-to-left line, a pair of brackets with one direction and
    " mirrored.
    "
    " Arabic letters take another form beside their neighbours. A font
    " does that with its OpenType tables, which the PDF classes do not
    " read; shape( ) picks the forms from the Arabic Presentation Forms
    " of Unicode instead, which the common fonts have glyphs for, and
    " joins lam and alef to their ligature. Shape a paragraph before its
    " lines are measured, reorder a line when it is drawn.
    "
    " zabaputil_cl_util_pdf_page=>text and zabaputil_cl_util_pdf_layout
    " do both by themselves; a text without such letters costs one look.

    TYPES:
      BEGIN OF ty_s_piece,
        index TYPE i,
        text  TYPE string,
      END OF ty_s_piece.
    TYPES ty_t_piece TYPE STANDARD TABLE OF ty_s_piece WITH DEFAULT KEY.

    "! Whether a text has Hebrew or Arabic in it - letters, their
    "! presentation forms, or a mark of the direction
    CLASS-METHODS has_rtl
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Whether a paragraph runs from right to left: its first letter is
    "! Hebrew or Arabic
    CLASS-METHODS is_rtl
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The Arabic letters of a text in the forms they take beside their
    "! neighbours, lam and alef as their ligature; the order stays. What
    "! is shaped already stays as it is
    CLASS-METHODS shape
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! One line in the order it is drawn in, from left to right; marks of
    "! the direction and other characters without a glyph are left out
    CLASS-METHODS visual
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! One line that is several texts - the pieces of a line with markup,
    "! each in a style of its own - in the order it is drawn in: the
    "! texts are shaped, the line is reordered as a whole, and what then
    "! stands side by side and comes from one text is one piece
    "! @parameter texts  | the texts of the line, in the order they are read
    "! @parameter result | the pieces from left to right, each with the
    "!                     index of its text
    CLASS-METHODS pieces
      IMPORTING
        texts         TYPE string_table
      RETURNING
        VALUE(result) TYPE ty_t_piece.

    "! A text as it is read: presentation forms as their letters again,
    "! without marks of the direction - what a search finds
    CLASS-METHODS plain
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The right-to-left mark (U+200F): in front of a line it says that
    "! the line belongs to a paragraph from right to left, whatever its
    "! first letter is. visual( ) reads it and leaves it out
    CLASS-METHODS mark
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    " the bidirectional classes of UAX #9, a letter each: L left to right,
    " R right to left, A Arabic letter, E European number, S its
    " separator (+ -), T its terminator (% and currencies), N Arabic
    " number, C common separator (, . :), M nonspacing mark, B boundary
    " neutral and formatting, W whitespace, O other neutral
    TYPES ty_class TYPE c LENGTH 1.
    TYPES:
      BEGIN OF ty_s_letter,
        code     TYPE i,
        "! its isolated form; the final one follows it, then - of a
        "! letter that joins to both sides - the initial and the medial one
        isolated TYPE i,
        forms    TYPE i,
      END OF ty_s_letter.
    TYPES:
      BEGIN OF ty_s_form,
        code   TYPE i,
        letter TYPE i,
        "! of a ligature: the alef that follows the lam
        second TYPE i,
      END OF ty_s_form.
    TYPES:
      BEGIN OF ty_s_range,
        low   TYPE i,
        high  TYPE i,
        class TYPE ty_class,
      END OF ty_s_range.
    TYPES:
      BEGIN OF ty_s_char,
        code     TYPE i,
        class    TYPE ty_class,
        original TYPE ty_class,
        level    TYPE i,
        "! of pieces( ): the text the character comes from
        origin   TYPE i,
      END OF ty_s_char.
    TYPES ty_t_char TYPE STANDARD TABLE OF ty_s_char WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_s_pair,
        first TYPE i,
        last  TYPE i,
      END OF ty_s_pair.

    CONSTANTS c_lam  TYPE i VALUE 1604.
    CONSTANTS c_lrm  TYPE i VALUE 8206.
    CONSTANTS c_rlm  TYPE i VALUE 8207.
    CONSTANTS c_alm  TYPE i VALUE 1564.
    CONSTANTS c_zwnj TYPE i VALUE 8204.
    CONSTANTS c_zwj  TYPE i VALUE 8205.
    CONSTANTS c_tatweel TYPE i VALUE 1600.

    CLASS-DATA gt_letter TYPE SORTED TABLE OF ty_s_letter WITH UNIQUE KEY code.
    CLASS-DATA gt_form   TYPE SORTED TABLE OF ty_s_form WITH UNIQUE KEY code.
    CLASS-DATA gt_range  TYPE STANDARD TABLE OF ty_s_range WITH DEFAULT KEY.
    CLASS-DATA gv_probe  TYPE string.
    CLASS-DATA gv_mark   TYPE string.
    CLASS-DATA gv_ready  TYPE abap_bool.

    "! Read the tables, once
    CLASS-METHODS init.

    "! The bidirectional class of a character
    CLASS-METHODS class_of
      IMPORTING
        code          TYPE i
      RETURNING
        VALUE(result) TYPE ty_class.

    "! How an Arabic character joins: D to both sides, R to the letter
    "! before it only, C causes joining (tatweel), T is transparent (a
    "! vowel mark), U does not join
    CLASS-METHODS joining
      IMPORTING
        code          TYPE i
      RETURNING
        VALUE(result) TYPE ty_class.

    "! The ligature of lam with an alef, isolated; 0 for another letter
    CLASS-METHODS lam_alef
      IMPORTING
        alef          TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The character a bracket is drawn as in a run from right to left
    CLASS-METHODS mirrored
      IMPORTING
        code          TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! A number of four hex digits
    CLASS-METHODS hex_number
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! The text of code points
    CLASS-METHODS text_of
      IMPORTING
        codes         TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint
      RETURNING
        VALUE(result) TYPE string.

    "! The characters of a line in the order they are drawn in - the
    "! Unicode Bidirectional Algorithm; marks of the direction stay in the
    "! table, for the caller to leave out
    CLASS-METHODS reorder
      CHANGING
        chars TYPE ty_t_char.

    "! Turn the characters from one index to another around
    CLASS-METHODS turn
      IMPORTING
        first TYPE i
        last  TYPE i
      CHANGING
        chars TYPE ty_t_char.

ENDCLASS.



CLASS zabaputil_cl_util_pdf_bidi IMPLEMENTATION.

  METHOD init.

    DATA lt_code   TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA ls_letter TYPE ty_s_letter.
    DATA ls_form   TYPE ty_s_form.
    DATA ls_range  TYPE ty_s_range.
    DATA lv_code   TYPE i.
    DATA lv_letters TYPE string.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_entry TYPE temp1.
    DATA lv_entry LIKE LINE OF lt_entry.
      DATA temp28 TYPE zabaputil_cl_util_pdf_bidi=>ty_s_form-second.
    DATA lv_ranges TYPE string.
    DATA lv_count TYPE i.

    IF gv_ready = abap_true.
      RETURN.
    ENDIF.
    gv_ready = abap_true.

    " the Arabic letters that have presentation forms: the letter, its
    " isolated form, how many forms follow one another there (Unicode
    " Character Database, the decompositions of FB50-FBFF and FE70-FEFC)
    lv_letters =
             `0621FE801 0622FE812 0623FE832 0624FE852 0625FE872 0626FE894 0627FE8D2 0628FE8F4 0629FE932 062AFE954` &&
             ` 062BFE994 062CFE9D4 062DFEA14 062EFEA54 062FFEA92 0630FEAB2 0631FEAD2 0632FEAF2 0633FEB14 0634FEB54` &&
             ` 0635FEB94 0636FEBD4 0637FEC14 0638FEC54 0639FEC94 063AFECD4 0641FED14 0642FED54 0643FED94 0644FEDD4` &&
             ` 0645FEE14 0646FEE54 0647FEE94 0648FEED2 0649FEEF2 064AFEF14 0671FB502 0679FB664 067AFB5E4 067BFB524` &&
             ` 067EFB564 067FFB624 0680FB5A4 0683FB764 0684FB724 0686FB7A4 0687FB7E4 0688FB882 068CFB842 068DFB822` &&
             ` 068EFB862 0691FB8C2 0698FB8A2 06A4FB6A4 06A6FB6E4 06A9FB8E4 06ADFBD34 06AFFB924 06B1FB9A4 06B3FB964` &&
             ` 06BAFB9E2 06BBFBA04 06BEFBAA4 06C0FBA42 06C1FBA64 06C5FBE02 06C6FBD92 06C7FBD72 06C8FBDB2 06C9FBE22` &&
             ` 06CBFBDE2 06CCFBFC4 06D0FBE44 06D2FBAE2 06D3FBB02`.
    SPLIT lv_letters AT ` ` INTO TABLE lt_entry.
    LOOP AT lt_entry INTO lv_entry.
      ls_letter-code = hex_number( substring( val = lv_entry
                                              len = 4 ) ).
      ls_letter-isolated = hex_number( substring( val = lv_entry
                                                  off = 4
                                                  len = 4 ) ).
      ls_letter-forms = substring( val = lv_entry
                                   off = 8 ).
      INSERT ls_letter INTO TABLE gt_letter.
      CLEAR ls_form.
      ls_form-letter = ls_letter-code.
      DO ls_letter-forms TIMES.
        ls_form-code = ls_letter-isolated + sy-index - 1.
        INSERT ls_form INTO TABLE gt_form.
      ENDDO.
    ENDLOOP.
    " lam with alef: with madda, with hamza above, with hamza below, plain -
    " isolated and final each
    ls_form-letter = c_lam.
    DO 8 TIMES.
      ls_form-code = 65269 + sy-index - 1.
      CASE ( sy-index - 1 ) DIV 2.
        WHEN 0.
          temp28 = 1570.
        WHEN 1.
          temp28 = 1571.
        WHEN 2.
          temp28 = 1573.
        WHEN OTHERS.
          temp28 = 1575.
      ENDCASE.
      ls_form-second = temp28.
      INSERT ls_form INTO TABLE gt_form.
    ENDDO.

    " the bidirectional classes of the characters below U+0900, of the
    " punctuation and symbols of U+2000-2BFF and U+3000-303F and of
    " U+FB00-FFFF: first, last, class - what is not listed is a letter
    " from left to right (Unicode Character Database, Bidi_Class)
    lv_ranges =
             `00000008B 0009000DW 000E001BB 001C0020W 00210022O 00230025T 0026002AO 002B002BS 002C002CC 002D002DS` &&
             ` 002E002FC 00300039E 003A003AC 003B0040O 005B0060O 007B007EO 007F0084B 00850085W 0086009FB 00A000A0C` &&
             ` 00A100A1O 00A200A5T 00A600A9O 00AB00ACO 00AD00ADB 00AE00AFO 00B000B1T 00B200B3E 00B400B4O 00B600B8O` &&
             ` 00B900B9E 00BB00BFO 00D700D7O 00F700F7O 02B902BAO 02C202CFO 02D202DFO 02E502EDO 02EF02FFO 0300036FM` &&
             ` 03740375O 037E037EO 03840385O 03870387O 03F603F6O 04830489M 058A058AO 058D058EO 058F058FT 05900590R` &&
             ` 059105BDM 05BE05BER 05BF05BFM 05C005C0R 05C105C2M 05C305C3R 05C405C5M 05C605C6R 05C705C7M 05C805FFR` &&
             ` 06000605N 06060607O 06080608A 0609060AT 060B060BA 060C060CC 060D060DA 060E060FO 0610061AM 061B064AA` &&
             ` 064B065FM 06600669N 066A066AT 066B066CN 066D066FA 06700670M 067106D5A 06D606DCM 06DD06DDN 06DE06DEO` &&
             ` 06DF06E4M 06E506E6A 06E706E8M 06E906E9O 06EA06EDM 06EE06EFA 06F006F9E 06FA0710A 07110711M 0712072FA` &&
             ` 0730074AM 074B07A5A 07A607B0M 07B107BFA 07C007EAR 07EB07F3M 07F407F5R 07F607F9O 07FA07FCR 07FD07FDM` &&
             ` 07FE0815R 08160819M 081A081AR 081B0823M 08240824R 08250827M 08280828R 0829082DM 082E0858R 0859085BM` &&
             ` 085C085FR 0860088FA 08900891N 08920897A 0898089FM 08A008C9A 08CA08E1M 08E208E2N 08E308FFM 2000200AW` &&
             ` 200B200DB 200F200FR 20102027O 20282029W 202A202EB 202F202FC 20302034T 20352043O 20442044C 2045205EO` &&
             ` 205F205FW 20602064B 2066206FB 20702070E 20742079E 207A207BS 207C207EO 20802089E 208A208BS 208C208EO` &&
             ` 20A020C0T 20D020F0M 21002101O 21032106O 21082109O 21142114O 21162118O 211E2123O 21252125O 21272127O` &&
             ` 21292129O 212E212ET 213A213BO 21402144O 214A214DO 2150215FO 2189218BO 21902211O 22122212S 22132213T` &&
             ` 22142335O 237B2394O 23962426O 2440244AO 24602487O 2488249BE 24EA26ABO 26AD27FFO 29002B73O 2B762B95O` &&
             ` 2B972BFFO 30003000W 30013004O 30083020O 302A302DM 30303030O 30363037O 303D303FO FB1DFB1DR FB1EFB1EM` &&
             ` FB1FFB28R FB29FB29S FB2AFB4FR FB50FD3DA FD3EFD4FO FD50FDCEA FDCFFDCFO FDF0FDFCA FDFDFDFFO FE00FE0FM` &&
             ` FE10FE19O FE20FE2FM FE30FE4FO FE50FE50C FE51FE51O FE52FE52C FE54FE54O FE55FE55C FE56FE5EO FE5FFE5FT` &&
             ` FE60FE61O FE62FE63S FE64FE66O FE68FE68O FE69FE6AT FE6BFE6BO FE70FEFEA FEFFFEFFB FF01FF02O FF03FF05T` &&
             ` FF06FF0AO FF0BFF0BS FF0CFF0CC FF0DFF0DS FF0EFF0FC FF10FF19E FF1AFF1AC FF1BFF20O FF3BFF40O FF5BFF65O` &&
             ` FFE0FFE1T FFE2FFE4O FFE5FFE6T FFE8FFEEO FFF9FFFDO`.
    SPLIT lv_ranges AT ` ` INTO TABLE lt_entry.
    LOOP AT lt_entry INTO lv_entry.
      ls_range-low = hex_number( substring( val = lv_entry
                                            len = 4 ) ).
      ls_range-high = hex_number( substring( val = lv_entry
                                             off = 4
                                             len = 4 ) ).
      ls_range-class = substring( val = lv_entry
                                  off = 8 ).
      INSERT ls_range INTO TABLE gt_range.
    ENDLOOP.

    " what has_rtl( ) looks for: Hebrew, Arabic, their presentation forms
    " and the marks of the direction
    lv_code = 1425.
    WHILE lv_code <= 1524.
      INSERT lv_code INTO TABLE lt_code.
      lv_code = lv_code + 1.
    ENDWHILE.
    lv_code = 1536.
    WHILE lv_code <= 1791.
      INSERT lv_code INTO TABLE lt_code.
      lv_code = lv_code + 1.
    ENDWHILE.
    lv_code = 64285.
    WHILE lv_code <= 64511.
      INSERT lv_code INTO TABLE lt_code.
      lv_code = lv_code + 1.
    ENDWHILE.
    lv_code = 65136.
    WHILE lv_code <= 65276.
      INSERT lv_code INTO TABLE lt_code.
      lv_code = lv_code + 1.
    ENDWHILE.
    INSERT c_lrm INTO TABLE lt_code.
    INSERT c_rlm INTO TABLE lt_code.
    " a system whose code page has no Hebrew and no Arabic cannot hold
    " these characters: there no text is one from right to left
    lv_count = lines( lt_code ).
    TRY.
        gv_probe = text_of( lt_code ).
        CLEAR lt_code.
        INSERT c_rlm INTO TABLE lt_code.
        gv_mark = text_of( lt_code ).
      CATCH cx_root.
        CLEAR gv_probe.
        CLEAR gv_mark.
    ENDTRY.
    IF strlen( gv_probe ) <> lv_count OR gv_probe CA `#?`.
      CLEAR gv_probe.
      CLEAR gv_mark.
    ENDIF.

  ENDMETHOD.

  METHOD hex_number.

    DATA lv_x TYPE x LENGTH 2.

    lv_x = val.
    result = lv_x.

  ENDMETHOD.

  METHOD text_of.

    DATA lv_x     TYPE x LENGTH 1.
    DATA lv_hex   TYPE string.
    DATA lt_hex   TYPE string_table.
    DATA lv_bytes TYPE xstring.

    " in UTF-8: one byte up to 7F, two up to 7FF, three up to FFFF, four;
    " collected in hex and converted once
    DATA lv_code LIKE LINE OF codes.
    LOOP AT codes INTO lv_code.
      IF lv_code < 128.
        lv_x = lv_code.
        lv_hex = lv_x.
      ELSEIF lv_code < 2048.
        lv_x = 192 + lv_code DIV 64.
        lv_hex = lv_x.
        lv_x = 128 + lv_code MOD 64.
        lv_hex = lv_hex && lv_x.
      ELSEIF lv_code < 65536.
        lv_x = 224 + lv_code DIV 4096.
        lv_hex = lv_x.
        lv_x = 128 + ( lv_code DIV 64 ) MOD 64.
        lv_hex = lv_hex && lv_x.
        lv_x = 128 + lv_code MOD 64.
        lv_hex = lv_hex && lv_x.
      ELSE.
        lv_x = 240 + lv_code DIV 262144.
        lv_hex = lv_x.
        lv_x = 128 + ( lv_code DIV 4096 ) MOD 64.
        lv_hex = lv_hex && lv_x.
        lv_x = 128 + ( lv_code DIV 64 ) MOD 64.
        lv_hex = lv_hex && lv_x.
        lv_x = 128 + lv_code MOD 64.
        lv_hex = lv_hex && lv_x.
      ENDIF.
      INSERT lv_hex INTO TABLE lt_hex.
    ENDLOOP.
    lv_hex = concat_lines_of( lt_hex ).
    lv_bytes = lv_hex.
    result = zabaputil_cl_util_pdf_context=>conv_get_string_by_xstring( lv_bytes ).

  ENDMETHOD.

  METHOD mark.

    init( ).
    result = gv_mark.

  ENDMETHOD.

  METHOD has_rtl.
    DATA temp1 TYPE xsdboolean.

    init( ).
    temp1 = boolc( val CA gv_probe ).
    result = temp1.

  ENDMETHOD.

  METHOD class_of.

    DATA lv_low  TYPE i VALUE 1.
    DATA lv_high TYPE i.
    DATA lv_mid  TYPE i.
      FIELD-SYMBOLS <range> TYPE zabaputil_cl_util_pdf_bidi=>ty_s_range.

    result = `L`.
    " a Latin letter, without looking
    IF ( code >= 65 AND code <= 90 ) OR ( code >= 97 AND code <= 122 ).
      RETURN.
    ENDIF.
    lv_high = lines( gt_range ).
    WHILE lv_low <= lv_high.
      lv_mid = ( lv_low + lv_high ) DIV 2.
      READ TABLE gt_range INDEX lv_mid ASSIGNING <range>.
      IF code < <range>-low.
        lv_high = lv_mid - 1.
      ELSEIF code > <range>-high.
        lv_low = lv_mid + 1.
      ELSE.
        result = <range>-class.
        RETURN.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD is_rtl.
    DATA temp29 TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_code LIKE LINE OF temp29.
      DATA lv_class TYPE zabaputil_cl_util_pdf_bidi=>ty_class.

    IF has_rtl( val ) = abap_false.
      RETURN.
    ENDIF.
    temp29 = zabaputil_cl_util_pdf_context=>c_get_codepoints( val ).
    LOOP AT temp29 INTO lv_code.
      lv_class = class_of( lv_code ).
      IF lv_class = `R` OR lv_class = `A`.
        result = abap_true.
        RETURN.
      ELSEIF lv_class = `L`.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD joining.
    FIELD-SYMBOLS <letter> TYPE zabaputil_cl_util_pdf_bidi=>ty_s_letter.
      DATA temp30 TYPE zabaputil_cl_util_pdf_bidi=>ty_class.
    DATA lv_class TYPE zabaputil_cl_util_pdf_bidi=>ty_class.

    result = `U`.
    IF code = c_tatweel OR code = c_zwj.
      result = `C`.
      RETURN.
    ELSEIF code = c_zwnj OR code < 1536.
      RETURN.
    ENDIF.
    READ TABLE gt_letter WITH KEY code = code ASSIGNING <letter>.
    IF <letter> IS ASSIGNED.
      CASE <letter>-forms.
        WHEN 4.
          temp30 = `D`.
        WHEN 2.
          temp30 = `R`.
        WHEN OTHERS.
          temp30 = `U`.
      ENDCASE.
      result = temp30.
      RETURN.
    ENDIF.
    lv_class = class_of( code ).
    IF lv_class = `M` OR lv_class = `B`.
      result = `T`.
    ENDIF.

  ENDMETHOD.

  METHOD lam_alef.

    DATA temp31 TYPE i.
    CASE alef.
      WHEN 1570.
        temp31 = 65269.
      WHEN 1571.
        temp31 = 65271.
      WHEN 1573.
        temp31 = 65273.
      WHEN 1575.
        temp31 = 65275.
      WHEN OTHERS.
        temp31 = 0.
    ENDCASE.
    result = temp31.

  ENDMETHOD.

  METHOD shape.

    TYPES temp2 TYPE STANDARD TABLE OF ty_class WITH DEFAULT KEY.
DATA lt_join   TYPE temp2.
    DATA lt_result TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_index  TYPE i.
    DATA lv_other  TYPE i.
    DATA lv_before TYPE abap_bool.
    DATA lv_after  TYPE abap_bool.
    DATA lv_form   TYPE i.
    DATA lt_code TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_count TYPE i.
    DATA lv_code LIKE LINE OF lt_code.
      FIELD-SYMBOLS <temp32> LIKE LINE OF lt_code.
      DATA temp33 LIKE sy-tabix.
      DATA lv_join LIKE LINE OF lt_join.
      FIELD-SYMBOLS <temp4> LIKE LINE OF lt_join.
      DATA temp5 LIKE sy-tabix.
        FIELD-SYMBOLS <temp34> LIKE LINE OF lt_join.
        DATA temp35 LIKE sy-tabix.
          FIELD-SYMBOLS <temp36> LIKE LINE OF lt_join.
          DATA temp37 LIKE sy-tabix.
          FIELD-SYMBOLS <temp6> LIKE LINE OF lt_join.
          DATA temp7 LIKE sy-tabix.
          DATA temp3 TYPE xsdboolean.
        FIELD-SYMBOLS <temp38> LIKE LINE OF lt_code.
        DATA temp39 LIKE sy-tabix.
          FIELD-SYMBOLS <temp40> LIKE LINE OF lt_join.
          DATA temp41 LIKE sy-tabix.
            FIELD-SYMBOLS <temp42> LIKE LINE OF lt_join.
            DATA temp43 LIKE sy-tabix.
            FIELD-SYMBOLS <temp8> LIKE LINE OF lt_join.
            DATA temp9 LIKE sy-tabix.
            FIELD-SYMBOLS <temp5> LIKE LINE OF lt_join.
            DATA temp6 LIKE sy-tabix.
            DATA temp4 TYPE xsdboolean.
      FIELD-SYMBOLS <letter> TYPE zabaputil_cl_util_pdf_bidi=>ty_s_letter.

    result = val.
    IF has_rtl( val ) = abap_false.
      RETURN.
    ENDIF.

    lt_code = zabaputil_cl_util_pdf_context=>c_get_codepoints( val ).
    lv_count = lines( lt_code ).
    LOOP AT lt_code INTO lv_code.
      INSERT joining( lv_code ) INTO TABLE lt_join.
    ENDLOOP.

    lv_index = 1.
    WHILE lv_index <= lv_count.
      temp33 = sy-tabix.
      READ TABLE lt_code INDEX lv_index ASSIGNING <temp32>.
      sy-tabix = temp33.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_code = <temp32>.
      temp5 = sy-tabix.
      READ TABLE lt_join INDEX lv_index ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_join = <temp4>.
      IF lv_join <> `D` AND lv_join <> `R`.
        INSERT lv_code INTO TABLE lt_result.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.

      " the letter before joins to this one: it joins to both sides, or
      " is a tatweel - the marks between them do not count
      lv_before = abap_false.
      lv_other = lv_index - 1.
      WHILE lv_other >= 1.
        temp35 = sy-tabix.
        READ TABLE lt_join INDEX lv_other ASSIGNING <temp34>.
        sy-tabix = temp35.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp34> <> `T`.
          temp37 = sy-tabix.
          READ TABLE lt_join INDEX lv_other ASSIGNING <temp36>.
          sy-tabix = temp37.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp7 = sy-tabix.
          READ TABLE lt_join INDEX lv_other ASSIGNING <temp6>.
          sy-tabix = temp7.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp3 = boolc( <temp36> = `D` OR <temp6> = `C` ).
          lv_before = temp3.
          EXIT.
        ENDIF.
        lv_other = lv_other - 1.
      ENDWHILE.

      " lam and the alef right behind it are one glyph
      IF lv_code = c_lam AND lv_index < lv_count.
        temp39 = sy-tabix.
        READ TABLE lt_code INDEX lv_index + 1 ASSIGNING <temp38>.
        sy-tabix = temp39.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_form = lam_alef( <temp38> ).
        IF lv_form > 0.
          IF lv_before = abap_true.
            lv_form = lv_form + 1.
          ENDIF.
          INSERT lv_form INTO TABLE lt_result.
          lv_index = lv_index + 2.
          CONTINUE.
        ENDIF.
      ENDIF.

      " this one joins to the letter behind it: that one joins to the
      " letter before it at all
      lv_after = abap_false.
      IF lv_join = `D`.
        lv_other = lv_index + 1.
        WHILE lv_other <= lv_count.
          temp41 = sy-tabix.
          READ TABLE lt_join INDEX lv_other ASSIGNING <temp40>.
          sy-tabix = temp41.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp40> <> `T`.
            temp43 = sy-tabix.
            READ TABLE lt_join INDEX lv_other ASSIGNING <temp42>.
            sy-tabix = temp43.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp9 = sy-tabix.
            READ TABLE lt_join INDEX lv_other ASSIGNING <temp8>.
            sy-tabix = temp9.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp6 = sy-tabix.
            READ TABLE lt_join INDEX lv_other ASSIGNING <temp5>.
            sy-tabix = temp6.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            temp4 = boolc( <temp42> = `D` OR <temp8> = `R` OR <temp5> = `C` ).
            lv_after = temp4.
            EXIT.
          ENDIF.
          lv_other = lv_other + 1.
        ENDWHILE.
      ENDIF.

      " isolated, final, initial, medial - in the order of the block
      READ TABLE gt_letter WITH KEY code = lv_code ASSIGNING <letter>.
      lv_form = <letter>-isolated.
      IF lv_before = abap_true AND lv_after = abap_true.
        lv_form = lv_form + 3.
      ELSEIF lv_after = abap_true.
        lv_form = lv_form + 2.
      ELSEIF lv_before = abap_true.
        lv_form = lv_form + 1.
      ENDIF.
      INSERT lv_form INTO TABLE lt_result.
      lv_index = lv_index + 1.
    ENDWHILE.

    result = text_of( lt_result ).

  ENDMETHOD.

  METHOD plain.

    DATA lt_result TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.

    FIELD-SYMBOLS <form> TYPE ty_s_form.
    DATA temp44 TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_code LIKE LINE OF temp44.

    result = val.
    IF has_rtl( val ) = abap_false.
      RETURN.
    ENDIF.
    temp44 = zabaputil_cl_util_pdf_context=>c_get_codepoints( val ).
    LOOP AT temp44 INTO lv_code.
      IF lv_code = c_lrm OR lv_code = c_rlm OR lv_code = c_alm.
        CONTINUE.
      ENDIF.
      IF lv_code >= 64336.
        UNASSIGN <form>.
        READ TABLE gt_form WITH KEY code = lv_code ASSIGNING <form>.
        IF <form> IS ASSIGNED.
          INSERT <form>-letter INTO TABLE lt_result.
          IF <form>-second > 0.
            INSERT <form>-second INTO TABLE lt_result.
          ENDIF.
          CONTINUE.
        ENDIF.
      ENDIF.
      INSERT lv_code INTO TABLE lt_result.
    ENDLOOP.
    result = text_of( lt_result ).

  ENDMETHOD.

  METHOD mirrored.

    DATA temp45 TYPE i.
    CASE code.
      WHEN 40.
        temp45 = 41.
      WHEN 41.
        temp45 = 40.
      WHEN 60.
        temp45 = 62.
      WHEN 62.
        temp45 = 60.
      WHEN 91.
        temp45 = 93.
      WHEN 93.
        temp45 = 91.
      WHEN 123.
        temp45 = 125.
      WHEN 125.
        temp45 = 123.
      WHEN 171.
        temp45 = 187.
      WHEN 187.
        temp45 = 171.
      WHEN 8249.
        temp45 = 8250.
      WHEN 8250.
        temp45 = 8249.
      WHEN OTHERS.
        temp45 = code.
    ENDCASE.
    result = temp45.

  ENDMETHOD.

  METHOD turn.

    DATA lv_low LIKE first.
    DATA lv_high LIKE last.
      DATA ls_low LIKE LINE OF chars.
      FIELD-SYMBOLS <temp10> LIKE LINE OF chars.
      DATA temp11 LIKE sy-tabix.
      DATA ls_high LIKE LINE OF chars.
      FIELD-SYMBOLS <temp12> LIKE LINE OF chars.
      DATA temp13 LIKE sy-tabix.
    lv_low = first.
    lv_high = last.
    WHILE lv_low < lv_high.
      temp11 = sy-tabix.
      READ TABLE chars INDEX lv_low ASSIGNING <temp10>.
      sy-tabix = temp11.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_low = <temp10>.
      temp13 = sy-tabix.
      READ TABLE chars INDEX lv_high ASSIGNING <temp12>.
      sy-tabix = temp13.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_high = <temp12>.
      MODIFY chars FROM ls_high INDEX lv_low.
      MODIFY chars FROM ls_low INDEX lv_high.
      lv_low = lv_low + 1.
      lv_high = lv_high - 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD visual.

    DATA lt_char   TYPE ty_t_char.
    DATA ls_char   TYPE ty_s_char.
    DATA lt_result TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA temp46 TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA lv_code LIKE LINE OF temp46.
    FIELD-SYMBOLS <char> LIKE LINE OF lt_char.

    result = val.
    IF has_rtl( val ) = abap_false.
      RETURN.
    ENDIF.

    temp46 = zabaputil_cl_util_pdf_context=>c_get_codepoints( val ).
    LOOP AT temp46 INTO lv_code.
      ls_char-code = lv_code.
      ls_char-class = class_of( lv_code ).
      ls_char-original = ls_char-class.
      INSERT ls_char INTO TABLE lt_char.
    ENDLOOP.
    reorder( CHANGING chars = lt_char ).

    LOOP AT lt_char ASSIGNING <char>.
      IF <char>-original = `B` OR <char>-code = c_lrm OR <char>-code = c_rlm OR <char>-code = c_alm.
        CONTINUE.
      ENDIF.
      INSERT <char>-code INTO TABLE lt_result.
    ENDLOOP.
    result = text_of( lt_result ).

  ENDMETHOD.

  METHOD pieces.

    DATA lt_char  TYPE ty_t_char.
    DATA ls_char  TYPE ty_s_char.
    DATA lt_code  TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
    DATA ls_piece TYPE ty_s_piece.
    DATA lv_rtl   TYPE abap_bool.

    DATA lv_text LIKE LINE OF texts.
      DATA temp47 TYPE zabaputil_cl_util_pdf_context=>ty_t_codepoint.
      DATA lv_code LIKE LINE OF temp47.
          DATA temp48 TYPE zabaputil_cl_util_pdf_bidi=>ty_s_piece.
    FIELD-SYMBOLS <char> LIKE LINE OF lt_char.
    LOOP AT texts INTO lv_text.
      ls_char-origin = sy-tabix.
      IF has_rtl( lv_text ) = abap_true.
        lv_rtl = abap_true.
        lv_text = shape( lv_text ).
      ENDIF.
      temp47 = zabaputil_cl_util_pdf_context=>c_get_codepoints( lv_text ).
      LOOP AT temp47 INTO lv_code.
        ls_char-code = lv_code.
        ls_char-class = class_of( lv_code ).
        ls_char-original = ls_char-class.
        INSERT ls_char INTO TABLE lt_char.
      ENDLOOP.
    ENDLOOP.

    " nothing from right to left: the texts as they are, one after the other
    IF lv_rtl = abap_false.
      LOOP AT texts INTO lv_text.
        IF lv_text IS NOT INITIAL.
          CLEAR temp48.
          temp48-index = sy-tabix.
          temp48-text = lv_text.
          INSERT temp48 INTO TABLE result.
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDIF.

    reorder( CHANGING chars = lt_char ).

    " what stands side by side and comes from one text is one piece
    LOOP AT lt_char ASSIGNING <char>.
      IF <char>-original = `B` OR <char>-code = c_lrm OR <char>-code = c_rlm OR <char>-code = c_alm.
        CONTINUE.
      ENDIF.
      IF <char>-origin <> ls_piece-index AND lt_code IS NOT INITIAL.
        ls_piece-text = text_of( lt_code ).
        INSERT ls_piece INTO TABLE result.
        CLEAR lt_code.
      ENDIF.
      ls_piece-index = <char>-origin.
      INSERT <char>-code INTO TABLE lt_code.
    ENDLOOP.
    IF lt_code IS NOT INITIAL.
      ls_piece-text = text_of( lt_code ).
      INSERT ls_piece INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD reorder.

    DATA lv_base   TYPE i.
    DATA lv_sos    TYPE ty_class.
    DATA lv_prev   TYPE ty_class.
    DATA lv_strong TYPE ty_class.
    DATA lv_left   TYPE ty_class.
    DATA lv_right  TYPE ty_class.
    DATA lv_index  TYPE i.
    DATA lv_end    TYPE i.
    DATA lv_max    TYPE i.
    DATA lv_level  TYPE i.
    TYPES temp3 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_open   TYPE temp3.
    DATA ls_pair   TYPE ty_s_pair.
    TYPES temp4 TYPE STANDARD TABLE OF ty_s_pair WITH DEFAULT KEY.
DATA lt_pair   TYPE temp4.

    FIELD-SYMBOLS <char> TYPE ty_s_char.

    DATA lv_count TYPE i.
    DATA temp49 TYPE zabaputil_cl_util_pdf_bidi=>ty_class.
      FIELD-SYMBOLS <temp50> LIKE LINE OF chars.
      DATA temp51 LIKE sy-tabix.
      FIELD-SYMBOLS <temp52> LIKE LINE OF chars.
      DATA temp53 LIKE sy-tabix.
      FIELD-SYMBOLS <temp54> LIKE LINE OF chars.
      DATA temp55 LIKE sy-tabix.
            FIELD-SYMBOLS <temp56> LIKE LINE OF lt_open.
            DATA temp57 LIKE sy-tabix.
            FIELD-SYMBOLS <temp58> LIKE LINE OF chars.
            DATA temp59 LIKE sy-tabix.
      DATA lv_same LIKE abap_false.
      DATA lv_opposite LIKE abap_false.
        FIELD-SYMBOLS <temp60> LIKE LINE OF chars.
        DATA temp61 LIKE sy-tabix.
          FIELD-SYMBOLS <temp62> LIKE LINE OF chars.
          DATA temp63 LIKE sy-tabix.
        FIELD-SYMBOLS <temp64> LIKE LINE OF chars.
        DATA temp65 LIKE sy-tabix.
        FIELD-SYMBOLS <temp66> LIKE LINE OF chars.
        DATA temp67 LIKE sy-tabix.
        FIELD-SYMBOLS <temp68> LIKE LINE OF chars.
        DATA temp69 LIKE sy-tabix.
        DATA temp70 TYPE zabaputil_cl_util_pdf_bidi=>ty_s_char-level.
        DATA temp71 TYPE zabaputil_cl_util_pdf_bidi=>ty_s_char-level.
        FIELD-SYMBOLS <temp72> LIKE LINE OF chars.
        DATA temp73 LIKE sy-tabix.
          FIELD-SYMBOLS <temp74> LIKE LINE OF chars.
          DATA temp75 LIKE sy-tabix.
    lv_count = lines( chars ).

    " the direction of the line: that of its first strong character (P2, P3)
    LOOP AT chars ASSIGNING <char> WHERE class = `L` OR class = `R` OR class = `A`.
      IF <char>-class <> `L`.
        lv_base = 1.
      ENDIF.
      EXIT.
    ENDLOOP.
    IF lv_base = 1.
      temp49 = `R`.
    ELSE.
      temp49 = `L`.
    ENDIF.
    lv_sos = temp49.

    " W1: a mark is what stands before it - and so is what has no width
    lv_prev = lv_sos.
    LOOP AT chars ASSIGNING <char>.
      IF <char>-class = `M` OR <char>-class = `B`.
        <char>-class = lv_prev.
      ENDIF.
      lv_prev = <char>-class.
    ENDLOOP.
    " W2: a European number after an Arabic letter is an Arabic number;
    " W3: an Arabic letter is a letter from right to left
    lv_strong = lv_sos.
    LOOP AT chars ASSIGNING <char>.
      CASE <char>-class.
        WHEN `L` OR `R` OR `A`.
          lv_strong = <char>-class.
        WHEN `E`.
          IF lv_strong = `A`.
            <char>-class = `N`.
          ENDIF.
      ENDCASE.
    ENDLOOP.
    LOOP AT chars ASSIGNING <char> WHERE class = `A`.
      <char>-class = `R`.
    ENDLOOP.
    " W4: one separator between two numbers of a kind belongs to them
    lv_index = 2.
    WHILE lv_index < lv_count.
      READ TABLE chars INDEX lv_index ASSIGNING <char>.
      temp51 = sy-tabix.
      READ TABLE chars INDEX lv_index - 1 ASSIGNING <temp50>.
      sy-tabix = temp51.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_left = <temp50>-class.
      temp53 = sy-tabix.
      READ TABLE chars INDEX lv_index + 1 ASSIGNING <temp52>.
      sy-tabix = temp53.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_right = <temp52>-class.
      IF lv_left = lv_right.
        IF ( <char>-class = `S` OR <char>-class = `C` ) AND lv_left = `E`.
          <char>-class = `E`.
        ELSEIF <char>-class = `C` AND lv_left = `N`.
          <char>-class = `N`.
        ENDIF.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.
    " W5: the terminators beside a European number belong to it
    lv_prev = ``.
    LOOP AT chars ASSIGNING <char>.
      IF <char>-class = `T` AND lv_prev = `E`.
        <char>-class = `E`.
      ENDIF.
      lv_prev = <char>-class.
    ENDLOOP.
    lv_index = lv_count - 1.
    WHILE lv_index >= 1.
      READ TABLE chars INDEX lv_index ASSIGNING <char>.
      IF <char>-class = `T`.
        temp55 = sy-tabix.
        READ TABLE chars INDEX lv_index + 1 ASSIGNING <temp54>.
        sy-tabix = temp55.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <char>-class = `T` AND <temp54>-class = `E`.
        <char>-class = `E`.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.
    " W6: the separators and terminators that are left are neutral;
    " W7: a European number after a letter from left to right is one
    lv_strong = lv_sos.
    LOOP AT chars ASSIGNING <char>.
      CASE <char>-class.
        WHEN `S` OR `T` OR `C`.
          <char>-class = `O`.
        WHEN `L` OR `R`.
          lv_strong = <char>-class.
        WHEN `E`.
          IF lv_strong = `L`.
            <char>-class = `L`.
          ENDIF.
      ENDCASE.
    ENDLOOP.

    " N0: a pair of brackets has one direction - that of the line when a
    " letter of it stands inside, else that of the letters inside when
    " the text before the pair runs their way too
    LOOP AT chars ASSIGNING <char> WHERE class = `O`.
      lv_index = sy-tabix.
      CASE <char>-code.
        WHEN 40 OR 91 OR 123.
          INSERT lv_index INTO TABLE lt_open.
        WHEN 41 OR 93 OR 125.
          " the nearest bracket that is open and of its kind; what was
          " opened inside of that pair has no partner
          lv_end = lines( lt_open ).
          WHILE lv_end >= 1.
            temp57 = sy-tabix.
            READ TABLE lt_open INDEX lv_end ASSIGNING <temp56>.
            sy-tabix = temp57.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ls_pair-first = <temp56>.
            temp59 = sy-tabix.
            READ TABLE chars INDEX ls_pair-first ASSIGNING <temp58>.
            sy-tabix = temp59.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF mirrored( <temp58>-code ) = <char>-code.
              ls_pair-last = lv_index.
              INSERT ls_pair INTO TABLE lt_pair.
              DELETE lt_open FROM lv_end.
              EXIT.
            ENDIF.
            lv_end = lv_end - 1.
          ENDWHILE.
      ENDCASE.
    ENDLOOP.
    SORT lt_pair BY first ASCENDING.
    LOOP AT lt_pair INTO ls_pair.
      lv_same = abap_false.
      lv_opposite = abap_false.
      lv_index = ls_pair-first + 1.
      WHILE lv_index < ls_pair-last.
        temp61 = sy-tabix.
        READ TABLE chars INDEX lv_index ASSIGNING <temp60>.
        sy-tabix = temp61.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_left = <temp60>-class.
        IF lv_left = `E` OR lv_left = `N`.
          lv_left = `R`.
        ENDIF.
        IF lv_left = lv_sos.
          lv_same = abap_true.
          EXIT.
        ELSEIF lv_left = `L` OR lv_left = `R`.
          lv_opposite = abap_true.
        ENDIF.
        lv_index = lv_index + 1.
      ENDWHILE.
      IF lv_same = abap_false AND lv_opposite = abap_false.
        CONTINUE.
      ENDIF.
      lv_right = lv_sos.
      IF lv_same = abap_false.
        " the letters inside run against the line: so do the brackets
        " when the text before them does
        lv_index = ls_pair-first - 1.
        WHILE lv_index >= 1.
          temp63 = sy-tabix.
          READ TABLE chars INDEX lv_index ASSIGNING <temp62>.
          sy-tabix = temp63.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_left = <temp62>-class.
          IF lv_left = `E` OR lv_left = `N`.
            lv_left = `R`.
          ENDIF.
          IF lv_left = `L` OR lv_left = `R`.
            lv_right = lv_left.
            EXIT.
          ENDIF.
          lv_index = lv_index - 1.
        ENDWHILE.
      ENDIF.
      READ TABLE chars INDEX ls_pair-first ASSIGNING <char>.
      <char>-class = lv_right.
      READ TABLE chars INDEX ls_pair-last ASSIGNING <char>.
      <char>-class = lv_right.
    ENDLOOP.

    " N1, N2: neutrals between two of a direction take it - a number
    " counts as right to left -, the others the direction of the line
    lv_index = 1.
    WHILE lv_index <= lv_count.
      READ TABLE chars INDEX lv_index ASSIGNING <char>.
      IF <char>-class <> `O` AND <char>-class <> `W`.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.
      lv_end = lv_index.
      WHILE lv_end < lv_count.
        temp65 = sy-tabix.
        READ TABLE chars INDEX lv_end + 1 ASSIGNING <temp64>.
        sy-tabix = temp65.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_right = <temp64>-class.
        IF lv_right <> `O` AND lv_right <> `W`.
          EXIT.
        ENDIF.
        lv_end = lv_end + 1.
      ENDWHILE.
      lv_left = lv_sos.
      IF lv_index > 1.
        temp67 = sy-tabix.
        READ TABLE chars INDEX lv_index - 1 ASSIGNING <temp66>.
        sy-tabix = temp67.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_left = <temp66>-class.
      ENDIF.
      lv_right = lv_sos.
      IF lv_end < lv_count.
        temp69 = sy-tabix.
        READ TABLE chars INDEX lv_end + 1 ASSIGNING <temp68>.
        sy-tabix = temp69.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_right = <temp68>-class.
      ENDIF.
      IF lv_left = `E` OR lv_left = `N`.
        lv_left = `R`.
      ENDIF.
      IF lv_right = `E` OR lv_right = `N`.
        lv_right = `R`.
      ENDIF.
      IF lv_left <> lv_right.
        lv_left = lv_sos.
      ENDIF.
      WHILE lv_index <= lv_end.
        READ TABLE chars INDEX lv_index ASSIGNING <char>.
        <char>-class = lv_left.
        lv_index = lv_index + 1.
      ENDWHILE.
    ENDWHILE.

    " I1, I2: the levels - even from left to right, odd from right to left
    LOOP AT chars ASSIGNING <char>.
      IF lv_base = 0.
        CASE <char>-class.
          WHEN `L`.
            temp70 = 0.
          WHEN `R`.
            temp70 = 1.
          WHEN OTHERS.
            temp70 = 2.
        ENDCASE.
        <char>-level = temp70.
      ELSE.
        CASE <char>-class.
          WHEN `R`.
            temp71 = 1.
          WHEN OTHERS.
            temp71 = 2.
        ENDCASE.
        <char>-level = temp71.
      ENDIF.
      IF <char>-level > lv_max.
        lv_max = <char>-level.
      ENDIF.
    ENDLOOP.
    " L1: the blanks at the end of the line have the direction of the line
    lv_index = lv_count.
    WHILE lv_index >= 1.
      READ TABLE chars INDEX lv_index ASSIGNING <char>.
      IF <char>-original <> `W` AND <char>-original <> `B`.
        EXIT.
      ENDIF.
      <char>-level = lv_base.
      lv_index = lv_index - 1.
    ENDWHILE.
    " L4: a bracket in a run from right to left opens the other way
    LOOP AT chars ASSIGNING <char>.
      IF <char>-level MOD 2 = 1.
        <char>-code = mirrored( <char>-code ).
      ENDIF.
    ENDLOOP.

    " L2: from the highest level down, every run at that level or above
    " is turned around
    lv_level = lv_max.
    WHILE lv_level >= 1.
      lv_index = 1.
      WHILE lv_index <= lv_count.
        temp73 = sy-tabix.
        READ TABLE chars INDEX lv_index ASSIGNING <temp72>.
        sy-tabix = temp73.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp72>-level < lv_level.
          lv_index = lv_index + 1.
          CONTINUE.
        ENDIF.
        lv_end = lv_index.
        WHILE lv_end < lv_count.
          temp75 = sy-tabix.
          READ TABLE chars INDEX lv_end + 1 ASSIGNING <temp74>.
          sy-tabix = temp75.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp74>-level < lv_level.
            EXIT.
          ENDIF.
          lv_end = lv_end + 1.
        ENDWHILE.
        turn( EXPORTING first = lv_index
                        last  = lv_end
              CHANGING  chars = chars ).
        lv_index = lv_end + 1.
      ENDWHILE.
      lv_level = lv_level - 1.
    ENDWHILE.

    " L3: turned around, the marks stand before their letter - a glyph
    " of no width is drawn after the one it belongs to
    lv_index = 1.
    WHILE lv_index <= lv_count.
      READ TABLE chars INDEX lv_index ASSIGNING <char>.
      IF <char>-original <> `M` OR <char>-level MOD 2 = 0.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.
      lv_end = lv_index.
      WHILE lv_end <= lv_count.
        READ TABLE chars INDEX lv_end ASSIGNING <char>.
        IF <char>-original <> `M` OR <char>-level MOD 2 = 0.
          EXIT.
        ENDIF.
        lv_end = lv_end + 1.
      ENDWHILE.
      IF lv_end <= lv_count.
        READ TABLE chars INDEX lv_end ASSIGNING <char>.
        IF <char>-level MOD 2 = 1.
          turn( EXPORTING first = lv_index
                          last  = lv_end
                CHANGING  chars = chars ).
        ENDIF.
      ENDIF.
      lv_index = lv_end + 1.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
