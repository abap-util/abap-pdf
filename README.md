# abap-pdf

Build PDF Forms Purely in ABAP. Runs on ABAP Cloud, on Standard ABAP from 7.50 on, and (branch `702`) down
to NetWeaver 7.02.

## What it does

Every form is just an ABAP class: the data in the definition, the layout of the document in the implementation:

```abap
CLASS zcl_delivery_note DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES zabaputil_if_util_pdf_data.

    TYPES:
      BEGIN OF ty_s_address,
        street   TYPE string,
        postcode TYPE string,
        city     TYPE string,
      END OF ty_s_address.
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
    DATA address TYPE ty_s_address.
    DATA bstnk   TYPE string.
    DATA bstdk   TYPE string.
    DATA t_items TYPE ty_t_item.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_delivery_note IMPLEMENTATION.

  METHOD zabaputil_if_util_pdf_data~get.

    result = `<form version="1"><TITLE>Delivery note</TITLE><FORMAT>A4</FORMAT><ORIENTATION>P</ORIENTATION><MARGIN` &&
             `_LEFT>20.00</MARGIN_LEFT><MARGIN_TOP>20.00</MARGIN_TOP><MARGIN_RIGHT>20.00</MARGIN_RIGHT><MARGIN_BOT` &&
             `TOM>20.00</MARGIN_BOTTOM><HEADER>Delivery note {VBELN}</HEADER><FOOTER>Page {page} of {pages}</FOOTE` &&
             `R><T_ELEMENT><item><TYPE>RECT</TYPE><NAME>Address window</NAME><FIXED>X</FIXED><X>20.00</X><Y>45.00<` &&
             `/Y><W>85.00</W><H>40.00</H><COLOR>BBBBBB</COLOR></item><item><TYPE>TEXT</TYPE><NAME>Address</NAME><F` &&
             `IXED>X</FIXED><X>24.00</X><Y>50.00</Y><W>77.00</W><TEXT>{NAME}&#10;{ADDRESS-STREET}&#10;{ADDRESS-POS` &&
             `TCODE} {ADDRESS-CITY}</TEXT><FONT>Helvetica</FONT><SIZE>10.00</SIZE><ALIGN>L</ALIGN></item><item><TY` &&
             `PE>TEXT</TYPE><NAME>Sender</NAME><FIXED>X</FIXED><EVERY_PAGE>X</EVERY_PAGE><X>120.00</X><Y>20.00</Y>` &&
             `<W>70.00</W><TEXT>ACME Corporation</TEXT><FONT>Helvetica-Bold</FONT><SIZE>12.00</SIZE><COLOR>003366<` &&
             `/COLOR><ALIGN>R</ALIGN></item><item><TYPE>SPACE</TYPE><NAME>Below the address</NAME><H>75.00</H></it` &&
             `em><item><TYPE>TEXT</TYPE><NAME>Headline</NAME><TEXT>Delivery note {VBELN}</TEXT><FONT>Helvetica-Bol` &&
             `d</FONT><SIZE>16.00</SIZE><ALIGN>L</ALIGN></item><item><TYPE>SPACE</TYPE><H>3.00</H></item><item><TY` &&
             `PE>TEXT</TYPE><NAME>Introduction</NAME><TEXT>Dear {NAME}, we deliver the following items of your ord` &&
             `er {BSTNK} from {BSTDK}.</TEXT><FONT>Helvetica</FONT><SIZE>10.00</SIZE><ALIGN>L</ALIGN></item><item>` &&
             `<TYPE>SPACE</TYPE><H>4.00</H></item><item><TYPE>TABLE</TYPE><NAME>Items</NAME><FONT>Helvetica</FONT>` &&
             `<SIZE>9.00</SIZE><SOURCE>T_ITEMS</SOURCE><T_COLUMN><item><NAME>POSNR</NAME><TITLE>Item</TITLE><WIDTH` &&
             `>15.00</WIDTH><ALIGN>R</ALIGN></item><item><NAME>MATNR</NAME><TITLE>Material</TITLE><WIDTH>35.00</WI` &&
             `DTH><ALIGN>L</ALIGN></item><item><NAME>ARKTX</NAME><TITLE>Description</TITLE><ALIGN>L</ALIGN></item>` &&
             `<item><NAME>LFIMG</NAME><TITLE>Quantity</TITLE><WIDTH>25.00</WIDTH><ALIGN>R</ALIGN></item><item><NAM` &&
             `E>MEINS</NAME><TITLE>Unit</TITLE><WIDTH>15.00</WIDTH><ALIGN>L</ALIGN></item></T_COLUMN></item><item>` &&
             `<TYPE>LINE</TYPE></item><item><TYPE>TEXT</TYPE><NAME>Closing</NAME><TEXT>Thank you for your order.</` &&
             `TEXT><FONT>Helvetica</FONT><SIZE>10.00</SIZE><ALIGN>L</ALIGN></item></T_ELEMENT></form>`.

  ENDMETHOD.

ENDCLASS.
```
Set the data at runtime and print it:

```abap
" Print the form zcl_delivery_note: an instance, its attributes, one call.
DATA(lo_form) = NEW zcl_delivery_note( ).

" the data of this print
lo_form->vbeln = `...`.
lo_form->name = `...`.
lo_form->address-street = `...`.
lo_form->address-postcode = `...`.
lo_form->address-city = `...`.
lo_form->bstnk = `...`.
lo_form->bstdk = `...`.
INSERT VALUE #( posnr = 1
                matnr = `...`
                arktx = `...`
                lfimg = 1
                meins = `...` ) INTO TABLE lo_form->t_items.

" the file, as an xstring - to download, to mail, to store
DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>print( lo_form ).
```

And that's it. You get:

<img width="588" height="840" alt="image" src="https://github.com/user-attachments/assets/eca94c42-a449-4761-b46f-05e50f106c5d" />

## Editor

Try out the editor in the browser - no system needed: https://abap2ui5-addons.github.io/app-pdf-forms/?app_start=z2ui5_cl_pdf_editor

<img width="1918" height="864" alt="image" src="https://github.com/user-attachments/assets/37e406ef-3c67-4439-9c27-19136dbd3fcf" />

You can build all kinds of forms, whatever you need:

<img width="962" height="707" alt="image" src="https://github.com/user-attachments/assets/79a2467c-e63f-4d65-b58a-ecffd4091015" />
<img width="956" height="754" alt="image" src="https://github.com/user-attachments/assets/c1826f5a-f4f0-4002-806b-d9619cea8649" />
<img width="971" height="874" alt="image" src="https://github.com/user-attachments/assets/d3f6a12d-1644-4e0d-a896-803dd2205be7" />

In the end, export the ABAP class and paste it into your system:

<img width="1212" height="760" alt="image" src="https://github.com/user-attachments/assets/0649a4d7-6a40-493b-bd8b-0df10ac864cd" />

If you prefer to have the editor on your own system, install [app-pdf-forms](https://github.com/abap2UI5-addons/app-pdf-forms).

Have fun.

## Installation

With [abapGit](https://abapgit.org): `main` on ABAP Cloud and Standard ABAP from 7.50 on,
the branch `702` on older releases. The repository installs alone - the system calls go
through its own copy of the context class of
[technical-api](https://github.com/abap-util/technical-api).

## Thanks

abap-pdf stands on the work of others - without these projects it would not have been possible:

**Where it started**
- [open-abap-pdf](https://github.com/open-abap/open-abap-pdf) by Lars Hvam (Heliconia Labs) - standalone PDF generation in ABAP, the same code on classic ABAP, ABAP Cloud and transpiled
- [zcl_pdf](https://github.com/beraadim/zcl_pdf) by Bjørn Espen Raadim - one pure ABAP class for PDFs on any ABAP system, years before
- [technical-api](https://github.com/abap-util/technical-api) - the utility catalog the PDF classes grew up in; the context class and the exception are copies of it

**Building and testing it without an SAP system**
- [abaplint](https://github.com/abaplint/abaplint) - the lint for Standard ABAP, ABAP Cloud and the downport to 7.02
- [abaplint transpiler](https://github.com/abaplint/transpiler) and [open-abap-core](https://github.com/open-abap/open-abap-core) - every unit test runs as JavaScript in Node.js
- [steampunk-2305-api-intersect-702](https://github.com/abapedia/steampunk-2305-api-intersect-702) (abapedia) - what ABAP Cloud and 7.02 both offer

**Checking the files and the barcodes**
- [veraPDF](https://verapdf.org) and [Mustang](https://github.com/ZUGFeRD/mustangproject) - PDF/A-3b and Factur-X validation on every change
- [factur-x](https://github.com/akretion/factur-x), [qpdf](https://github.com/qpdf/qpdf), [pikepdf](https://github.com/pikepdf/pikepdf), [pypdf](https://github.com/py-pdf/pypdf), [poppler](https://poppler.freedesktop.org) and [fontTools](https://github.com/fonttools/fonttools) - the files, fonts and fields read back while they were developed
- [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) and [zxing-wasm](https://github.com/Sec-ant/zxing-wasm) - every printed barcode scanned back; [python-barcode](https://github.com/WhyNotHugo/python-barcode), [segno](https://github.com/heuer/segno) and [bwip-js](https://github.com/metafloor/bwip-js) - the symbol tables of Code 128 and QR
- [DejaVu fonts](https://dejavu-fonts.github.io) - the TrueType font of the PDF/A test

**The editor**
- [abap2UI5](https://github.com/abap2UI5/abap2UI5) - the framework of [app-pdf-forms](https://github.com/abap2UI5-addons/app-pdf-forms)
- [pdfme](https://pdfme.com), served by [custom-controls](https://github.com/abap2UI5-addons/custom-controls) - the canvas to draw a form on

And the specifications behind it all: the PDF Reference (Adobe, ISO 32000), the Adobe font metrics of the standard fonts, TrueType, PNG, JPEG, zlib, ISO/IEC 15417 (Code 128), 18004 (QR), 16022 (Data Matrix), the GS1 General Specifications, PDF/A (ISO 19005-3) and Factur-X / ZUGFeRD.

## License

MIT
