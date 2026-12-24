// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Api.Signature.Interfaces;

interface

uses
  System.SysUtils;

type
  // The signature dictionary of a signed signature field (its /V). The signature keeps its document alive.
  //
  // Nothing is verified: the signature is read as the file holds it, like PDFBox's PDSignature. A signature with broken
  // data does not break the document: the entry gives an empty result and the problem goes to the log callback of the
  // load options. A text entry that is missing gives an empty string.
  IPdfSignature = interface
    ['{7E3A1C59-4B82-4D6F-9A05-C8E2D1F4B763}']

    // The name of the signer (/Name)
    function Name: string;
    function Reason: string;
    function Location: string;
    function ContactInfo: string;
    // True when /M holds a date (read like the dates of the document information)
    function HasSignDate: Boolean;
    // The wall clock time of /M, without its time zone; 0 when HasSignDate is false
    function SignDate: TDateTime;
    // The offset of the time zone of /M in minutes east of UTC (+01:00 is 60): SignDate minus the offset is the UTC time
    function SignDateOffsetMinutes: Integer;
    // The handler (/Filter, for example Adobe.PPKLite) and the format (/SubFilter, for example adbe.pkcs7.detached)
    function Filter: string;
    function SubFilter: string;
    // The pairs of offset and length of the signed bytes of the file. Empty when /ByteRange is no array; an item that is
    // no number gives -1.
    function ByteRange: TArray<Int64>;
    // The bytes of /Contents as the file holds them (usually a DER encoded PKCS#7 object padded with zeros). An encrypted
    // document does not encrypt them, so they are never decrypted. Empty when /Contents is no string.
    function Contents: TBytes;
    // True when the signed bytes are the whole file except the signature value itself: ByteRange has exactly two
    // ranges, the first starts at offset 0, the second ends at the end of the file, and the gap between them is one
    // hexadecimal string and nothing else, whose bytes are the bytes of Contents. False after an incremental update
    // that came after the signature, for a ByteRange that is missing or malformed, and for a gap that holds anything
    // else. The signature itself is not verified: True says which bytes a verifier has to hash, not that the hash
    // is right. The document reads the file for this once for each signature dictionary and keeps the answer.
    function CoversWholeDocument: Boolean;
  end;

implementation

end.
