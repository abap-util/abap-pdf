# abap-pdf

Build PDF files and forms purely in ABAP - no Adobe Document Services, no spool, no
Smart Forms. Runs on ABAP Cloud, on Standard ABAP from 7.50 on, and (branch `702`) down
to NetWeaver 7.02.

```abap
DATA(lo_pdf) = zabaputil_cl_util_pdf=>create( ).
lo_pdf->add_page( )->set_font( lo_pdf->font( `Helvetica` ) )->text( x = 20 y = 30 val = `Hello` ).
DATA(lv_file) = lo_pdf->render( ).
```

## What it does

- **The engine**: pages, text that wraps, tables over several pages with sums and
  carry-overs, lines, rectangles, images (JPEG, PNG), the 14 standard fonts and embedded
  TrueType/OpenType fonts (subset), bookmarks, links, form fields, encryption (AES-128),
  attachments, a page of another PDF as background
- **Barcodes**, drawn as bars of the PDF: Code 128, GS1-128 (with the check digit of a
  key given one digit short), EAN-13, QR, Data Matrix - also as a column of a table
- **Forms as data** (`zabaputil_cl_util_pdf_form`): elements in the flow or at fixed
  positions, placeholders for the components of a structure or the public attributes of
  an object, blocks per row, conditions, formats for dates and amounts. A form is text -
  `stringify( )` / `parse( )` - so a class can carry its form
  (`zabaputil_if_util_pdf_data`) and be printed with `print( )`
- **PDF/A-3b and Factur-X / ZUGFeRD**: `set_pdfa( )`, `attach_invoice( )`. Every change is
  checked by veraPDF and Mustang (workflow `pdf_validate`)

```abap
DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>render( val  = ls_form
                                                   data = ls_delivery ).
```

## Installation

With [abapGit](https://abapgit.org): `main` on ABAP Cloud and Standard ABAP from 7.50 on,
the branch `702` on older releases. The repository installs alone - the system calls go
through its own copy of the context class of
[technical-api](https://github.com/abap-util/technical-api).

The form editor is [app-pdf-forms](https://github.com/abap2UI5-addons/app-pdf-forms), an
[abap2UI5](https://github.com/abap2UI5/abap2UI5) app installed next to this repository.

## The classes

| Class | Purpose |
|---|---|
| `zabaputil_cl_util_pdf` | the document: pages, fonts, images, PDF/A, e-invoices, encryption, render |
| `zabaputil_cl_util_pdf_page` | drawing at fixed positions |
| `zabaputil_cl_util_pdf_layout` | flowing text and tables, header and footer, page breaks |
| `zabaputil_cl_util_pdf_form`, `zabaputil_if_util_pdf_data`, `zabaputil_cl_util_pdf_demo` | the form as data and its printout; a class that is a form, and one by example |
| `zabaputil_cl_util_pdf_source` | the class of a form read as source - for an editor without the class |
| `zabaputil_cl_util_pdf_barcode` | Code 128, GS1-128, EAN-13, QR, Data Matrix |
| `zabaputil_cl_util_pdf_font_std`, `_font_ttf`, `zabaputil_if_util_pdf_font` | the standard fonts and embedded fonts |
| `zabaputil_cl_util_pdf_image`, `_writer`, `_reader`, `_crypt` | images, the file format, reading a PDF, encryption |
| `zabaputil_cl_util_pdf_context`, `zabaputil_cx_util_pdf_error` | the system calls and the exception - copies from technical-api |

## Development

```bash
npm ci
npm test        # lint (7.50, Cloud), rename check, unit tests in Node.js
```

See [AGENTS.md](AGENTS.md) for how the classes are built and checked.

## License

MIT
