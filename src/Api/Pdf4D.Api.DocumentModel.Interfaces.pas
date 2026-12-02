// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
unit Pdf4D.Api.DocumentModel.Interfaces;

interface

uses
  Pdf4D.Api.TextOptions,
  Pdf4D.Model.Document,
  Pdf4D.Model.Page,
  Pdf4D.Text.PositionedText;

type
  // Gives code that needs more than IPdfDocument (the renderer) the document of the model layer. A document implements it
  // next to IPdfDocument; ask for it with Supports.
  IPdfDocumentModel = interface
    ['{9F1B3D6A-7C28-4E05-A3B9-5D0E8F2C4A71}']
    // Valid as long as the IPdfDocument, or a page of it, is alive
    function ModelDocument: TPDDocument;
    // The positioned text of the pages that the options select, as ExtractTextWithPositions reads it, but the object of the text layer
    // itself (glyphs, fonts, paragraph starts). The caller owns the result.
    function ExtractPositioned(const Options: TPdfTextOptions): TPdfPositionedText;
  end;

  // The same for a page: gives code that needs the page of the model layer (the extraction of images) what IPdfPage keeps inside.
  // A page implements it next to IPdfPage; ask for it with Supports.
  IPdfPageModel = interface
    ['{6C2E8A14-3B79-4D50-91F6-A8D3B7E05C42}']
    // Valid as long as the IPdfPage is alive
    function ModelPage: TPDPage;
  end;

implementation

end.
