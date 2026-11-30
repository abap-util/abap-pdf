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

## In detail

```abap
" Draw at fixed positions - coordinates in mm from the top left corner
DATA(lo_pdf)  = zabaputil_cl_util_pdf=>create( unit = `mm` ).
DATA(lo_page) = lo_pdf->add_page( ).
lo_page->set_font( font = lo_pdf->font( `Helvetica-Bold` ) size = 16 ).
lo_page->text( x = 20 y = 30 val = `Delivery note 4711` ).
lo_page->set_fill_color( `E8E8E8` )->rect( x = 20 y = 35 w = 170 h = 10 style = `DF` ).
lo_page->image( image = lo_pdf->image( lv_logo_png ) x = 150 y = 10 w = 40 ).
lo_page->rounded_rect( x = 20 y = 50 w = 80 h = 30 r = 5 style = `DF` ).
lo_page->move_to( x = 20 y = 90 )->line_to( x = 60 y = 90 )->curve_to( x1 = 70 y1 = 90 x2 = 70 y2 = 110 x3 = 60 y3 = 110 )->close_path( )->draw_path( `D` ).
" a watermark: see-through and turned; save( ) / restore( ) keep it to itself
lo_page->save( )->set_alpha( `0.2` ).
lo_page->set_font( font = lo_pdf->font( `Helvetica-Bold` ) size = 80 ).
lo_page->text_rotated( x = 105 y = 170 val = `DRAFT` angle = 45 align = `C` ).
lo_page->restore( ).
" rotate( ) turns everything that follows, clip_rect( ) cuts it off

" Barcodes as vector graphics: Code 128, EAN-13, QR, Data Matrix
zabaputil_cl_util_pdf_barcode=>draw_symbol( page = lo_page type = `QR` val = lv_url x = 150 y = 230 w = 30 h = 30 ).
zabaputil_cl_util_pdf_barcode=>draw_symbol( page = lo_page type = `CODE128` val = `4711-0815` x = 20 y = 230 w = 60 h = 15 ).
DATA(lt_rows) = zabaputil_cl_util_pdf_barcode=>qr( val = lv_url ecc = `H` ). " the modules, `1` dark
" A page of an existing PDF - a letterhead - under the page, or anywhere in any size
DATA(lo_letterhead) = lo_pdf->import_page( lv_letterhead_pdf ).
lo_page->background( lo_letterhead ).
lo_page->place( page = lo_letterhead x = 150 y = 250 w = 40 ).
" Fields of a fillable form: text and check box, with their appearance
lo_page->field_text( name = `name` x = 45 y = 20 w = 80 h = 9 value = `Ada` ).
lo_page->field_checkbox( name = `agreed` x = 45 y = 36 w = 6 checked = abap_true ).
" Bookmarks (the outline beside the pages) and links to a page of the document
lo_pdf->add_bookmark( title = `Delivery note` )->add_bookmark( title = `Items` level = 2 y = 80 ).
lo_page->link_page( x = 20 y = 30 w = 80 h = 6 page = 2 ).
" A file embedded into the document, listed by the viewer as an attachment
lo_pdf->attach( name = `delivery.csv` content = lv_csv mime = `text/csv` description = `Items` ).
" PDF/A-3b for archiving: XMP metadata, sRGB output intent, file identifier - with
" embedded fonts only (font_ttf); render( ) raises for a standard font or a missing glyph
lo_pdf->set_pdfa( ).
" Encrypted (AES-128): a password to open it - empty for none - and one for the owner
lo_pdf->set_password( user = `` owner = lv_owner_pw
                      permissions = zabaputil_cl_util_pdf_crypt=>cs_permission-print ).
" An e-invoice (ZUGFeRD 2 / Factur-X 1.0): PDF/A-3b with the CII XML attached and the
" Factur-X metadata - the XML is the caller's, nothing checks it
lo_pdf->attach_invoice( xml = lv_cii_xml level = `EN 16931` ).
DATA(lv_file) = lo_pdf->render( ). " => xstring

" Flow text and tables over pages
DATA(lo_layout) = NEW zabaputil_cl_util_pdf_layout( lo_pdf ).
lo_layout->set_font( font = lo_pdf->font( ) size = 10 ).
lo_layout->text( `A paragraph that wraps at the right margin ...` ).
lo_layout->rich_text( `Markup: <b>bold</b>, <i>italic</i>, <u>underlined</u>, <color=CC0000>red</color>` ).
" Justified text, space around paragraphs, no single lines at a page break
lo_layout->set_paragraph_spacing( after = 3 )->set_keep_lines( min = 2 ).
lo_layout->text( val = lv_long_text align = `J` ).
lo_layout->table( columns = VALUE #( ( name = `MATNR` title = `Material`    width = 40 align = `L` )
                                     ( name = `MAKTX` title = `Description` width = 0  align = `L` )
                                     ( name = `MENGE` title = `Quantity`    width = 25 align = `R` ) )
                  rows    = lt_items ). " the header row is repeated on every page
" Sums, a subtotal per group, a carry-over at the page break, stripes and lines
lo_layout->table( columns = lt_columns
                  rows    = lt_items
                  options = VALUE #( t_sum = VALUE #( ( `NETWR` ) ) group = `MATKL` carry = abap_true
                                     total_text = `Total` zebra = `F0F0F0`
                                     border = zabaputil_cl_util_pdf_layout=>cs_border-rows ) ).
lo_layout->set_footer( `Page {page} of {pages}` ).
" or in parts, of several lines, with an image - for every page or the first one
lo_layout->set_header_area( VALUE #( left = |ACME Ltd\nMain Street 1| right = `{page}/{pages}`
                                     image = lo_pdf->image( lv_logo_png ) image_align = `C` image_h = 12 ) ).
lo_layout->set_header_area( val = VALUE #( ) first_page = abap_true ). " no header on page 1
lo_layout->finish( ).
```

```abap
" A form: the document described as data, printed with the data of one order
DATA(ls_form) = zabaputil_cl_util_pdf_form=>new_form( ).
ls_form-t_element = VALUE #(
    ( type = zabaputil_cl_util_pdf_form=>cs_type-text  text = `Delivery note {VBELN}` size = 16 font = `Helvetica-Bold` )
    ( type = zabaputil_cl_util_pdf_form=>cs_type-table source = `T_ITEMS`
      t_column = VALUE #( ( name = `MATNR` title = `Material` width = 40 align = `L` )
                          ( name = `MENGE` title = `Quantity` width = 25 align = `R` ) ) ) ).
DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>render( val = ls_form data = ls_delivery ).

" A placeholder may say how its value is shown - in the format of the user who prints:
"   {BSTDK:date}  {UZEIT:time}  {RATE:number}  {RATE:number:2}
"   {NETWR:amount:WAERS}  {MENGE:quantity:MEINS}  {NETWR:amount:EUR}

" An element is printed only when a component is filled (condition = `NAME`, or
" `!NAME` when it is empty); a REPEAT element prints the elements of its block once
" per row of a table - placeholders in the block name the components of the row
ls_form-t_element = VALUE #( BASE ls_form-t_element
    ( type = zabaputil_cl_util_pdf_form=>cs_type-text   text = `Remark: {REMARK}` condition = `REMARK` )
    ( type = zabaputil_cl_util_pdf_form=>cs_type-repeat name = `item` source = `T_ITEMS` )
    ( type = zabaputil_cl_util_pdf_form=>cs_type-text   block = `item` text = `{POSNR} {MATNR} {MENGE:quantity:MEINS}` ) ).

" Header and footer in parts (left, center, right), of several lines, with a logo,
" and a first page of its own - a letterhead
ls_form-header_area  = VALUE #( left = |{ `{COMPANY}` }\n{ `{STREET}` }| right = `Page {page} of {pages}` ).
ls_form-first_page   = abap_true.
ls_form-header_first = VALUE #( image = lv_logo_png image_align = `R` image_h = 15 ).

" What the form names that the data does not have - placeholders, table and image
" sources, table columns - with the element they are in (an editor marks them)
DATA(lt_unknown) = zabaputil_cl_util_pdf_form=>check( val = ls_form data = ls_delivery ).

" The data may be an object instead: its public attributes are what the form prints.
" A class that implements zabaputil_if_util_pdf_data is a whole form: the attributes are its
" data, and its method get( ) returns the form as text - what an editor shows to copy
DATA(lo_note) = NEW zabaputil_cl_util_pdf_demo( ).
lo_note->vbeln = `80004711`.
lv_pdf = zabaputil_cl_util_pdf_form=>print( lo_note ).

" What an editor works with: the fields of the class, the form as data and as text,
" and an instance with sample values in everything the class leaves initial
DATA(lt_fields) = zabaputil_cl_util_pdf_form=>fields( lo_note ).
ls_form = zabaputil_cl_util_pdf_form=>form_of( lo_note ).
DATA(lv_text) = zabaputil_cl_util_pdf_form=>stringify( ls_form ).   " <form version="1"><FORMAT>A4</FORMAT>...
ls_form = zabaputil_cl_util_pdf_form=>parse( lv_text ).
DATA(li_sample) = zabaputil_cl_util_pdf_form=>data_sample( `ZABAPUTIL_CL_UTIL_PDF_DEMO` ).
```


| Class | Purpose |
|---|---|
| `zabaputil_cl_util_pdf` | the document: pages, fonts, images, properties, `render( )` |
| `zabaputil_cl_util_pdf_page` | one page: text (also turned), lines, rectangles (also with rounded corners), ellipses, free paths, images, links at fixed positions; rotation, clipping and transparency |
| `zabaputil_cl_util_pdf_layout` | flowing content: wrapped paragraphs, tables over several pages (sums, subtotals, carry-over, zebra stripes, line styles; a row higher than a page is cut between its lines), header and footer |
| `zabaputil_cl_util_pdf_font_std` | the standard fonts (Helvetica, Times, Courier) with their metrics - Western European text, nothing embedded; other characters in a fallback font (`lo_pdf->set_fallback_font( lo_pdf->font_ttf( lv_ttf ) )`), `lo_pdf->missing_chars( )` lists what no font had |
| `zabaputil_cl_util_pdf_font_ttf` | an embedded TrueType or OpenType font (`lo_pdf->font_ttf( lv_ttf )`) - any script the font has glyphs for; only the glyphs in use are embedded (`subset = abap_false` for the whole file). An .otf with PostScript outlines is embedded whole, of a collection (.ttc) the font of `index` |
| `zabaputil_cl_util_pdf_barcode` | Code 128 - the barcode of delivery notes, pick lists and bin labels - and GS1-128 for data in the notation `(00)340123450000000017` (an SSCC); EAN-13, QR (versions 1-40, L/M/Q/H) and Data Matrix (ECC 200); drawn as rectangles on a page; a form element of type `BARCODE`, or a column of a table; a GS1 key given one digit short gets its check digit |
| `zabaputil_cl_util_pdf_reader` | a page of an existing PDF file (cross-reference tables or streams, object streams, incremental updates) as a form XObject - a letterhead; a form's `background` |
| `zabaputil_cl_util_pdf_crypt` | encryption with the standard security handler, revision 4, AES-128 - RC4, AES and CBC in plain ABAP, MD5 from the context class |
| `zabaputil_cl_util_pdf_image` | JPEG and PNG images, PNG with transparency, interlaced PNG |
| `zabaputil_cl_util_pdf_form` | a form as data - elements in the flow or at fixed positions, `{NAME}` placeholders for the components of the data - and its printout; an absolute form (`ty_s_form-absolute`) places every element at its x, y, w, h, as a designer with a canvas draws it, and moves what stands below a table - or below a text whose lines need more than its h - to where it ends |
| `zabaputil_if_util_pdf_data`, `zabaputil_cl_util_pdf_demo` | a form as one class - its public attributes are the data, `get( )` returns the form as text - and one by example |
| `zabaputil_cl_util_pdf_source` | the class of a form as source code, for a form editor without the class: its name, the fields its declarations offer, data for a preview made from them, the text of the form in its `get( )` - and the source again with another form, a class for a form that has none, the statements that print it |
| `zabaputil_cl_util_pdf_writer` | the file format: objects, streams, cross-reference table |
| `zabaputil_cl_util_pdf_context`, `zabaputil_cx_util_pdf_error` | the system calls and the exception - copies from technical-api |

## Development

```bash
npm ci
npm test        # lint (7.50, Cloud), rename check, unit tests in Node.js
```

See [AGENTS.md](AGENTS.md) for how the classes are built and checked.

## License

MIT
