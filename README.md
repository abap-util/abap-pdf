# abap-pdf

Build PDF forms purely in ABAP. One Form is one ABAP Class.

Runs on ABAP Cloud, on Standard ABAP from 7.50 on, and (branch `702`) down to NetWeaver 7.02.

## A form is a class

The definition holds the data, the implementation holds the layout:

```abap
CLASS zcl_delivery_note DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabaputil_if_util_pdf_data.

    TYPES:
      BEGIN OF ty_s_item,
        posnr TYPE i,
        matnr TYPE string,
        arktx TYPE string,
        lfimg TYPE p LENGTH 8 DECIMALS 2,
        meins TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    " what is PUBLIC is what the form can print
    DATA vbeln   TYPE string.
    DATA name    TYPE string.
    DATA t_items TYPE ty_t_item.

ENDCLASS.

CLASS zcl_delivery_note IMPLEMENTATION.

  METHOD zabaputil_if_util_pdf_data~get.

    " the layout - written by the editor
    result = `<form version="1"><TITLE>Delivery note</TITLE><FORMAT>A4</FORMAT>` &&
             `<HEADER>Delivery note {VBELN}</HEADER><FOOTER>Page {page} of {pages}</FOOTER>` &&
             `...</form>`.

  ENDMETHOD.

ENDCLASS.
```

## Print it

Fill the attributes, make one call:

```abap
DATA(lo_form) = NEW zcl_delivery_note( ).

lo_form->vbeln = `80004711`.
lo_form->name  = `ACME Corporation`.
INSERT VALUE #( posnr = 10
                matnr = `M-01`
                arktx = `Pump`
                lfimg = 12
                meins = `PC` ) INTO TABLE lo_form->t_items.

" the file, as an xstring - to download, to mail, to store, to print
DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>print( lo_form ).
```

And that's it:

<img width="240" alt="The printed delivery note" src="https://github.com/user-attachments/assets/eca94c42-a449-4761-b46f-05e50f106c5d" />

## Build forms with the editor

Nobody writes the layout by hand. Draw the form in the editor, export the class, paste it into your system.

**[Try it in the browser](https://abap2ui5-addons.github.io/app-pdf-forms/?app_start=z2ui5_cl_pdf_editor)** - no system needed.

<img width="600" alt="The form editor" src="https://github.com/user-attachments/assets/37e406ef-3c67-4439-9c27-19136dbd3fcf" />

It comes with 18 samples to start from - invoices, delivery notes, labels, letters:

<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/79a2467c-e63f-4d65-b58a-ecffd4091015" />
<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/c1826f5a-f4f0-4002-806b-d9619cea8649" />
<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/d3f6a12d-1644-4e0d-a896-803dd2205be7" />

To run the editor on your own system, install [app-pdf-forms](https://github.com/abap2UI5-addons/app-pdf-forms). Printing does not need it.

## What is in the box

- Texts that wrap, tables over several pages with sums, headers and footers
- Images (PNG, JPEG), standard fonts and embedded TrueType fonts
- Barcodes: Code 128, GS1-128, EAN-13, QR, Data Matrix
- PDF/A-3b and Factur-X / ZUGFeRD, attachments, bookmarks, form fields, password protection
- An existing PDF page as the background of a form
- Tagged PDF for screen readers (PDF/UA-1): headings, paragraphs, tables and figures in a structure tree
- Digital signatures: the file leaves room, a signer of yours (SSF, a signing service) fills it
- Hebrew and Arabic: text from right to left, Arabic letters joined (with an embedded font that has them),
  tables and lists mirrored
- Simple HTML as input: `zabaputil_cl_util_pdf_html=>render( `<h1>Hello</h1><p>A <b>bold</b> word.</p>` )`,
  or as an element of a form
- One form in several languages: `zabaputil_cl_util_pdf_form=>print( data = lo_form language = `de` )`

## Installation

With [abapGit](https://abapgit.org) - one pull, no dependencies:

- `main` on ABAP Cloud and Standard ABAP from 7.50 on
- the branch `702` on older releases

## Contributing

The project is at an early stage. Issues and pull requests are welcome - see [AGENTS.md](AGENTS.md) for how the
code is built and tested.

## Thanks

abap-pdf stands on the work of others:

- **Where it started:** [open-abap-pdf](https://github.com/open-abap/open-abap-pdf) by Lars Hvam and
  [zcl_pdf](https://github.com/beraadim/zcl_pdf) by Bjørn Espen Raadim
- **Ideas taken from:** [abapPDF](https://github.com/IbrahimAsiriDev/abappdf) and
  [abapPDF Cloud](https://github.com/IbrahimAsiriDev/abappdf-cloud) by Ibrahim Asiri - HTML as the input of a
  document, and tables from right to left
- **Built and tested without an SAP system:** [abaplint](https://github.com/abaplint/abaplint), the
  [abaplint transpiler](https://github.com/abaplint/transpiler), [open-abap-core](https://github.com/open-abap/open-abap-core)
  and [steampunk-2305-api-intersect-702](https://github.com/abapedia/steampunk-2305-api-intersect-702)
- **Files and barcodes checked with:** [veraPDF](https://verapdf.org), [Mustang](https://github.com/ZUGFeRD/mustangproject),
  [factur-x](https://github.com/akretion/factur-x), [qpdf](https://github.com/qpdf/qpdf),
  [pikepdf](https://github.com/pikepdf/pikepdf), [pypdf](https://github.com/py-pdf/pypdf),
  [poppler](https://poppler.freedesktop.org), [fontTools](https://github.com/fonttools/fonttools),
  [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp), [zxing-wasm](https://github.com/Sec-ant/zxing-wasm),
  [python-barcode](https://github.com/WhyNotHugo/python-barcode), [segno](https://github.com/heuer/segno),
  [bwip-js](https://github.com/metafloor/bwip-js), [unicode-bidi](https://github.com/servo/unicode-bidi) (through
  [python-bidi](https://github.com/MeirKriheli/python-bidi)), [arabic-reshaper](https://github.com/mpcabd/python-arabic-reshaper)
  and the [DejaVu fonts](https://dejavu-fonts.github.io)
- **The editor:** [abap2UI5](https://github.com/abap2UI5/abap2UI5) and [pdfme](https://pdfme.com), served by
  [custom-controls](https://github.com/abap2UI5-addons/custom-controls)

## License

MIT - see [LICENSE](LICENSE). What of the work of others is in the classes - the two projects they
started from, the copies of the context class, the tables of the barcodes, the font metrics of
Adobe, the character properties of Unicode - is listed with its notice and its licence in
[LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).
