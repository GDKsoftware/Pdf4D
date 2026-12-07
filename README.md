# Pdf4D

<img src="assets/logo.png" align="right" width="128" alt="Pdf4D logo"/>

[![Release](https://img.shields.io/github/v/release/GDKsoftware/Pdf4D?color=002151)](https://github.com/GDKsoftware/Pdf4D/releases)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-65BA13)](LICENSE)
![Delphi](https://img.shields.io/badge/Delphi-12%2B-002151)
![Platforms](https://img.shields.io/badge/platforms-Win32%20%7C%20Win64%20%7C%20Linux64-65BA13)
![Frameworks](https://img.shields.io/badge/frameworks-VCL%20%7C%20FMX-002151)
[![Tests: DUnitX](https://img.shields.io/badge/tests-DUnitX-65BA13)](tests)

Pdf4D is a Delphi library to read and view PDF files. Unlike many other PDF libraries, it is not a wrapper: it is based on the open source [Apache PDFBox](https://pdfbox.apache.org/) library and is fully native.

It offers interfaces to read the content of a PDF, including images and signatures. The viewer is available for VCL and FMX and can optionally use Skia for rendering.

## Features

- Open and decrypt PDF files
- Support for protected PDF files (RC4 and AES)
- Read permissions
- Decompression (Flate, LZW, ASCII85, ASCIIHex and RunLength, with predictors)
- Read the document structure (info, pages, outline, links, form fields, attachments, digital signatures)
- Extract text
- Render to bitmap
- Content as a model, exportable to JSON
- VCL and FMX viewer with hover, text selection and overlays to mark text

See the complete documentation in [docs/api](docs/api/README.md) and the guide in [docs/usage.md](docs/usage.md).

## Platforms

- Delphi 12 or newer. Built and tested on Delphi 13.
- Win32, Win64 and Linux64

## Usage

### Viewer component

![The invoice demo: a field that gets the focus is marked in the PDF, and text selected in the viewer fills the field](docs/images/viewer.gif)

### In code

```delphi
uses
  System.SysUtils,
  System.Generics.Collections,
  Pdf4D.Api.Document,
  Pdf4D.Api.Document.Interfaces,
  Pdf4D.Api.Signature.Interfaces,
  Pdf4D.Api.Attachment.Interfaces;

function ReadPDF(const FileName: string): TList<string>;
begin
  Result := TList<string>.Create;

  const Document: IPdfDocument = TPdfDocument.Load(FileName);
  const Info: IPdfDocumentInfo = Document.Info;

  Result.Add(Document.PageCount.ToString);
  Result.Add(Info.Title);
  Result.Add(Info.Author);

  if Document.HasSignature then
  begin
    for var Signature: IPdfSignature in Document.Signatures do
    begin
      var AsText := 'Signature: ' + Signature.Name;
      if Signature.HasSignDate then
        AsText := AsText + ', signed on ' + DateTimeToStr(Signature.SignDate);

      AsText := AsText + ', whole document: ' +
                BoolToStr(Signature.CoversWholeDocument, True);

      Result.Add(AsText);
    end;
  end;

  if Document.HasAttachments then
  begin
    for var Attachment in Document.Attachments do
    begin
      Result.Add(Attachment.FileName + ': ' +
                 Length(Attachment.Data).ToString + ' bytes');
    end;
  end;
end;
```

## Building and testing

```powershell
./build.ps1 -Platform All
```

The script builds the packages, compiles the demos and builds and runs the three test projects. See `docs/building.md`.

## License

Apache License 2.0, see `LICENSE` and `NOTICE`. Pdf4D is a derived work of Apache PDFBox. The native rasterizer (`src\Render\Native`) is a port of tiny-skia, which is licensed under the BSD 3-Clause License (`licenses\tiny-skia-BSD-3-Clause.txt`, named in `NOTICE`).
