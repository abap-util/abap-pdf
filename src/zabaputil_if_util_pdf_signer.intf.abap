INTERFACE zabaputil_if_util_pdf_signer
  PUBLIC.

  " Who signs a PDF file. The PDF classes write the field of the signature,
  " leave room for it and say which bytes of the file it covers
  " (zabaputil_cl_util_pdf=>set_signature); the signature itself - a key that
  " nobody may read, a certificate, a hash, perhaps a time stamp of an
  " authority - is made by a class that implements this interface with
  " what its system has for that: on Standard ABAP the Secure Store and
  " Forwarding functions with a PSE, elsewhere a signing service.
  "
  "   lo_pdf->set_signature( signer = NEW zcl_my_signer( )
  "                          reason = `Approved` ).
  "   DATA(lv_file) = lo_pdf->render( ).

  "! Sign the bytes of a file
  "! @parameter data   | every byte of the file but the room for the
  "!                     signature - what the digest is made of
  "! @parameter result | the signature: a CMS SignedData (PKCS #7), DER
  "!                     encoded, without the content (detached), with the
  "!                     certificate of the signer in it
  METHODS sign
    IMPORTING
      data          TYPE xstring
    RETURNING
      VALUE(result) TYPE xstring.

ENDINTERFACE.
