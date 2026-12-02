#!/usr/bin/env python3
"""Writes the small test files of tests/corpus/generated/extract (standard library only, deterministic).

images-rotated: the same image on pages with /Rotate 0, 90, 180 and 270 and a CropBox with an offset.
images-reuse:   one XObject drawn five times, an image in a form and an inline image; page 2: a form that draws itself.
images-filters: images with DCT, Flate, Flate and DCT, CCITT, Indexed, CMYK, ICCBased, a soft mask, a mask, a stencil, damaged Flate data and
                a JPX stream that is not valid JPEG 2000 (the files are only listed, not decoded, by the image listing).
text-rotated:   the words LL, LR, UR and UL at the four corners of the CropBox, on pages with /Rotate 0, 90, 180 and 270 and a CropBox with an
                offset, and a fifth page with a negative CropBox.
shapes:         five pages: stroked lines, rectangles and thin filled rectangles, curves, a Type 3 font with path glyphs and 200 000 small
                rectangles.
links-widgets:  URI, GoTo and named links over words, a text field, a check box and a field with two widgets on two pages (one without /P).
Run this script again and the bytes are the same. The CCITT stream comes from tests/corpus/generated/render/ccitt.pdf.
"""
import importlib.util
import os
import re
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
OUT = os.path.join(ROOT, 'tests', 'corpus', 'generated', 'extract')

_spec = importlib.util.spec_from_file_location('render_pdfs', os.path.join(HERE, 'make-render-pdfs.py'))
render_pdfs = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(render_pdfs)
Doc = render_pdfs.Doc
read = render_pdfs.read


def write(name, doc):
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, name + '.pdf'), 'wb') as stream:
        stream.write(doc.build())
    print(name)


def rgb_image(doc, extra='', width=2, height=2, compress=False):
    data = bytes((x * 60 + y * 30 + c * 20) % 256 for y in range(height) for x in range(width) for c in range(3))
    return doc.stream('/Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB /BitsPerComponent 8 %s'
                      % (width, height, extra), data, compress)


# ---------------------------------------------------------------------------------------------------------- rotated
def images_rotated():
    doc = Doc()
    image = rgb_image(doc)
    for rotate in (0, 90, 180, 270):
        doc.page('q 100 0 0 50 120 200 cm /Im0 Do Q', '/XObject << /Im0 %d 0 R >>' % image, '0 0 600 800',
                 extra='/CropBox [50 100 550 700] /Rotate %d' % rotate)
    write('images-rotated', doc)


# ------------------------------------------------------------------------------------------------------------ text
def text_rotated():
    doc = Doc()
    font = doc.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>')
    resources = '/Font << /F1 %d 0 R >>' % font

    def corners(x0, y0, x1, y1):
        words = (('LL', x0 + 20, y0 + 20), ('LR', x1 - 60, y0 + 20), ('UR', x1 - 60, y1 - 40), ('UL', x0 + 20, y1 - 40))
        return chr(10).join('BT /F1 12 Tf %d %d Td (%s) Tj ET' % (x, y, word) for word, x, y in words)

    for rotate in (0, 90, 180, 270):
        doc.page(corners(50, 100, 550, 700), resources, '0 0 600 800', extra='/CropBox [50 100 550 700] /Rotate %d' % rotate)
    doc.page(corners(-300, -400, 300, 400), resources, '-300 -400 300 400')
    write('text-rotated', doc)


# ------------------------------------------------------------------------------------------------------------ reuse
def images_reuse():
    doc = Doc()
    shared = rgb_image(doc)
    other = rgb_image(doc, width=3, height=1)
    third = rgb_image(doc, width=1, height=3)
    form = doc.stream('/Type /XObject /Subtype /Form /BBox [0 0 100 100] /Matrix [1 0 0 1 0 0] '
                      '/Resources << /XObject << /ImF %d 0 R >> >>' % other, 'q 40 0 0 20 5 5 cm /ImF Do Q')
    # A form that draws an image and then itself: the engine must stop at the second Do
    loop_number = doc.next_number
    loop = doc.stream('/Type /XObject /Subtype /Form /BBox [0 0 100 100] '
                      '/Resources << /XObject << /ImL %d 0 R /FmLoop %d 0 R >> >>' % (third, loop_number),
                      'q 10 0 0 30 0 0 cm /ImL Do Q /FmLoop Do')
    assert loop == loop_number
    content = []
    for i in range(5):
        content.append('q 30 0 0 30 %d 600 cm /Im0 Do Q' % (20 + i * 50))
    content.append('q 1 0 0 1 300 300 cm /Fm0 Do Q')
    content.append('q 50 0 0 50 100 100 cm BI /W 2 /H 2 /CS /RGB /BPC 8 /F /AHx ID 0000FF 00FF00 FF0000 FFFFFF> EI Q')
    doc.page('\n'.join(content), '/XObject << /Im0 %d 0 R /Fm0 %d 0 R >>' % (shared, form), '0 0 600 800')
    # Its own page: PDFBox has no guard against a form that draws itself and fails the page with a stack overflow
    doc.page('q 1 0 0 1 200 200 cm /FmLoop Do Q', '/XObject << /FmLoop %d 0 R >>' % loop, '0 0 600 800')
    write('images-reuse', doc)


# ---------------------------------------------------------------------------------------------------------- filters
def jpeg_size(data):
    position = 2
    while position < len(data):
        marker = data[position + 1]
        length = int.from_bytes(data[position + 2:position + 4], 'big')
        if marker in (0xC0, 0xC1, 0xC2):
            return int.from_bytes(data[position + 7:position + 9], 'big'), int.from_bytes(data[position + 5:position + 7], 'big')
        position += 2 + length
    raise ValueError('no frame header')


def ccitt_stream():
    """The dictionary entries and the data of the first CCITT image of render/ccitt.pdf, with the decode parameters inline."""
    pdf = read(os.path.join(ROOT, 'tests', 'corpus', 'generated', 'render', 'ccitt.pdf'))
    for match in re.finditer(rb'<<\n/Length (\d+)\n(.*?)>>\nstream\r?\n', pdf, re.DOTALL):
        entries = match.group(2).decode('latin-1')
        if '/CCITTFaxDecode' not in entries:
            continue
        data = pdf[match.end():match.end() + int(match.group(1))]
        # The parameters of the first image are in an object stream: Columns 96, Rows 64, BlackIs1 true, K -1 (Group 4)
        entries = re.sub(r'/DecodeParms \d+ 0 R', '/DecodeParms << /Columns 96 /Rows 64 /BlackIs1 true /K -1 >>', entries)
        return entries.replace('\n', ' '), data
    raise ValueError('no CCITT image in ccitt.pdf')


def images_filters():
    doc = Doc()
    jpeg = read(os.path.join(ROOT, 'tests', 'reference', 'jpeg', 'rgb444.jpg'))
    jpeg_width, jpeg_height = jpeg_size(jpeg)
    jpeg_dict = '/Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB /BitsPerComponent 8' % (jpeg_width, jpeg_height)
    images = []

    # 0 DCT
    images.append(doc.stream(jpeg_dict + ' /Filter /DCTDecode', jpeg))
    # 1 Flate RGB
    images.append(rgb_image(doc, width=4, height=4, compress=True))
    # 2 Flate and DCT
    images.append(doc.stream(jpeg_dict + ' /Filter [/FlateDecode /DCTDecode]', zlib.compress(jpeg, 9)))
    # 3 CCITT
    ccitt_dict, ccitt_data = ccitt_stream()
    images.append(doc.stream(ccitt_dict, ccitt_data))
    # 4 Indexed
    palette = '<FF0000 00FF00 0000FF FFFF00>'
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace [/Indexed /DeviceRGB 3 %s] /BitsPerComponent 8' % palette,
                             bytes((x + y) % 4 for y in range(4) for x in range(4))))
    # 5 CMYK
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 2 /Height 2 /ColorSpace /DeviceCMYK /BitsPerComponent 8',
                             bytes(range(0, 64, 4))))
    # 6 SMask
    smask = doc.stream('/Type /XObject /Subtype /Image /Width 2 /Height 2 /ColorSpace /DeviceGray /BitsPerComponent 8', bytes([0, 85, 170, 255]))
    images.append(rgb_image(doc, extra='/SMask %d 0 R' % smask, compress=True))
    # 7 stencil mask
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 8 /Height 8 /ImageMask true /BitsPerComponent 1',
                             bytes([0xAA, 0x55] * 4)))
    # 8 damaged Flate data
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode',
                             b'this is not zlib data at all'))
    # 9 JPX that is not valid JPEG 2000
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 4 /Height 4 /Filter /JPXDecode', b'\x00\x00\x00\x0cjP  \r\n\x87\n stub'))
    # 10 ICCBased
    profile = doc.stream('/N 3 /Alternate /DeviceRGB', read(os.path.join(ROOT, 'tests', 'icc', 'sRGB.icc')), compress=True)
    images.append(doc.stream('/Type /XObject /Subtype /Image /Width 2 /Height 2 /ColorSpace [/ICCBased %d 0 R] /BitsPerComponent 8' % profile,
                             bytes(range(12))))
    # 11 explicit /Mask (a stencil image)
    stencil = doc.stream('/Type /XObject /Subtype /Image /Width 2 /Height 2 /ImageMask true /BitsPerComponent 1', bytes([0x80, 0x40]))
    images.append(rgb_image(doc, extra='/Mask %d 0 R' % stencil))

    content = []
    names = []
    for index, number in enumerate(images):
        names.append('/Im%d %d 0 R' % (index, number))
        content.append('q 40 0 0 40 %d %d cm /Im%d Do Q' % (20 + (index % 6) * 60, 700 - (index // 6) * 60, index))
    doc.page('\n'.join(content), '/XObject << %s >>' % ' '.join(names), '0 0 400 800')
    write('images-filters', doc)


# ------------------------------------------------------------------------------------------------------- undecodable
def images_undecodable():
    doc = Doc()
    images = [
        # No bits per component
        doc.stream('/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceRGB /BitsPerComponent 0', bytes(48)),
        # A filter that does not exist
        doc.stream('/Type /XObject /Subtype /Image /Width 4 /Height 4 /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /NoSuchDecode', bytes(48)),
    ]
    content = ['q 40 0 0 40 %d 100 cm /Im%d Do Q' % (20 + index * 60, index) for index in range(len(images))]
    doc.page('\n'.join(content), '/XObject << %s >>' % ' '.join('/Im%d %d 0 R' % (i, n) for i, n in enumerate(images)), '0 0 200 200')
    write('images-undecodable', doc)


# ----------------------------------------------------------------------------------------------------------- shapes
def shapes():
    doc = Doc()
    # Page 0: a table of stroked lines and a polyline; the page is 400 x 400 so that the page y is 400 minus the user y
    lines = ['1 w 50 300 m 250 300 l S', '50 200 m 250 200 l S', '50 300 m 50 200 l S', '250 300 m 250 200 l S',
             '3 w 100 100 m 150 100 l 150 150 l S']
    doc.page(chr(10).join(lines), '', '0 0 400 400')
    # Page 1: rectangles and thin filled rectangles
    rects = ['2 w 60 60 80 40 re S', '0 0 1 rg 160 60 50 40 re f', '3 w 0 1 0 rg 260 60 60 40 re B',
             '0 g 20 150 200 0.5 re f', '300 100 1 100 re f', '30 250 100 1.5 re f', '30 270 100 1.6 re f', '1 w 20 20 m 40 20 l 40 40 l h S']
    doc.page(chr(10).join(rects), '', '0 0 400 400')
    # Page 2: a curve, a path with lines and a curve, a path of a rectangle and a curve, and one plain line
    curves = ['1 w 300 300 m 350 350 380 300 350 250 c S', '20 20 m 60 20 l 60 60 80 80 100 60 c S',
              '120 120 40 40 re 200 200 m 220 230 240 230 260 200 c S', '20 380 m 380 380 l S']
    doc.page(chr(10).join(curves), '', '0 0 400 400')
    # Page 3: a Type 3 font whose glyph is a filled square, shown three times, and one line
    glyph = doc.stream('', '1000 0 0 0 1000 1000 d1 0 0 800 800 re f')
    font = doc.add('<< /Type /Font /Subtype /Type3 /FontBBox [0 0 1000 1000] /FontMatrix [0.001 0 0 0.001 0 0] /CharProcs << /sq %d 0 R >> '
                   '/Encoding << /Type /Encoding /Differences [97 /sq] >> /FirstChar 97 /LastChar 97 /Widths [1000] >>' % glyph)
    doc.page('BT /T3 20 Tf 100 300 Td (aaa) Tj ET 1 w 20 20 m 100 20 l S', '/Font << /T3 %d 0 R >>' % font, '0 0 400 400')
    # Page 4: 200 000 small rectangles
    flood = chr(10).join('%d %d 3 3 re f' % (10 + (index % 100) * 3, 10 + (index // 100 % 100) * 3) for index in range(200000))
    contents = doc.stream('', flood, True)
    number = doc.add('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 400 400] /Contents %d 0 R /Resources << >> >>' % contents)
    doc.pages.append(number)
    write('shapes', doc)


# ------------------------------------------------------------------------------------------------------ links-widgets
def links_widgets():
    doc = Doc()
    font = doc.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>')
    # The annotations come first so that the numbers of the pages can be worked out: 9 annotations and fields, then the two pages
    base = doc.next_number
    count = 11
    page0 = base + count + 1
    page1 = base + count + 3
    annot = '/Type /Annot /Subtype /Link /Border [0 0 0]'
    objects = [
        '<< %s /Rect [44 295 82 314] /A << /S /URI /URI (https://example.com/pdf4d) >> >>' % annot,
        '<< %s /Rect [18 245 46 262] /Dest [%d 0 R /Fit] >>' % (annot, page1),
        '<< %s /Rect [18 195 100 212] /A << /S /Named /N /NextPage >> >>' % annot,
        # The text field name; field and widget in one dictionary
        '<< /Type /Annot /Subtype /Widget /FT /Tx /T (name) /V (Kees) /Rect [20 100 120 120] /P %d 0 R >>' % page0,
        '<< /Type /Annot /Subtype /Widget /FT /Btn /T (agree) /V /Yes /AS /Yes /Rect [20 60 40 80] /P %d 0 R >>' % page0,
        # The field with two widgets: the first has /P, the second has none and is found in /Annots of its page
        '<< /FT /Tx /T (both) /V (shared) /Kids [%d 0 R %d 0 R] >>' % (base + 6, base + 7),
        '<< /Type /Annot /Subtype /Widget /Parent %d 0 R /Rect [200 100 300 120] /P %d 0 R >>' % (base + 5, page0),
        '<< /Type /Annot /Subtype /Widget /Parent %d 0 R /Rect [100 250 200 280] >>' % (base + 5),
        # A widget that no page lists and that has no /P: it is left out of the model
        '<< /Type /Annot /Subtype /Widget /FT /Tx /T (orphan) /V (lost) /Rect [10 10 50 30] >>',
        # A field without a rectangle
        '<< /FT /Tx /T (hidden) /V (none) >>',
        '<< /FT /Sig /T (signature) /Rect [300 300 380 340] /P %d 0 R /Subtype /Widget /Type /Annot >>' % page0,
    ]
    assert len(objects) == count
    for body in objects:
        doc.add(body)
    content0 = 'BT /F1 12 Tf 20 300 Td (Visit Pdf4D today) Tj ET BT /F1 12 Tf 20 250 Td (Next page) Tj ET BT /F1 12 Tf 20 200 Td (Named link) Tj ET'
    annots0 = ' '.join('%d 0 R' % (base + index) for index in (0, 1, 2, 3, 4, 6, 10))
    assert doc.page(content0, '/Font << /F1 %d 0 R >>' % font, '0 0 400 400', extra='/Annots [%s]' % annots0) == page0
    assert doc.page('BT /F1 12 Tf 60 340 Td (Second page) Tj ET', '/Font << /F1 %d 0 R >>' % font, '0 0 400 400',
                    extra='/CropBox [50 100 350 400] /Annots [%d 0 R]' % (base + 7)) == page1
    doc.catalog_extra = '/AcroForm << /Fields [%s] >>' % ' '.join('%d 0 R' % (base + index) for index in (3, 4, 5, 8, 9, 10))
    write('links-widgets', doc)


if __name__ == '__main__':
    images_rotated()
    text_rotated()
    images_reuse()
    images_filters()
    images_undecodable()
    shapes()
    links_widgets()
